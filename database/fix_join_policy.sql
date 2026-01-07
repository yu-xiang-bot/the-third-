-- 修复访客无法加入房间的问题
-- 问题：原来的策略只允许访客或房主更新房间，但访客第一次加入时 guest_id 为 null
-- 解决：允许任何用户加入 waiting 状态的房间（设置 guest_id 和 status）

-- 删除旧的策略
DROP POLICY IF EXISTS "Users can join rooms" ON public.game_rooms;

-- 创建新的策略 - 允许任何用户加入 waiting 状态的房间
CREATE POLICY "Users can join waiting rooms" ON public.game_rooms
FOR UPDATE
USING (
  auth.uid() = guest_id OR           -- 已加入的访客可以更新
  auth.uid() = host_id OR            -- 房主可以更新
  status = 'waiting'                 -- 任何用户都可以查看并尝试加入 waiting 状态的房间
)
WITH CHECK (
  auth.uid() = guest_id OR           -- 已加入的访客可以保持更新
  auth.uid() = host_id OR            -- 房主可以更新
  (                                 -- 新访客可以加入房间
    status = 'ready' AND
    guest_id = auth.uid()            -- 设置自己的 ID 为访客
  )
);

-- 完成提示
-- 如果执行成功，您应该看到 "Success. No rows returned"
-- 现在访客应该可以成功加入房间了

