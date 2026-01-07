# 联机功能数据库快速设置指南

## 问题诊断

控制台错误：`Could not find table 'public.game_rooms' in schema cache`

**原因**：Supabase数据库中缺少联机游戏房间表

## 快速解决方案

### 方法 1：仅创建联机房间表（推荐）

如果您只需要测试联机功能，可以只创建必要的表：

1. 访问 https://supabase.com/dashboard
2. 登录您的账户
3. 选择您的项目（vlturfwdcjlrsoswkzvr）
4. 点击左侧菜单的 **"SQL Editor"**
5. 点击 **"New query"**
6. 复制以下内容并粘贴到编辑器中：

```sql
-- 创建联机游戏房间表
CREATE TABLE IF NOT EXISTS public.game_rooms (
  id TEXT PRIMARY KEY,
  host_id UUID REFERENCES auth.users NOT NULL,
  host_email TEXT,
  guest_id UUID REFERENCES auth.users,
  status TEXT DEFAULT 'waiting' NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT (now() AT TIME ZONE 'utc') NOT NULL,
  started_at TIMESTAMP WITH TIME ZONE,
  ended_at TIMESTAMP WITH TIME ZONE
);

-- 创建索引
CREATE INDEX IF NOT EXISTS game_rooms_status_idx ON public.game_rooms(status);
CREATE INDEX IF NOT EXISTS game_rooms_created_at_idx ON public.game_rooms(created_at DESC);

-- 启用行级安全策略
ALTER TABLE public.game_rooms ENABLE ROW LEVEL SECURITY;

-- 创建访问策略
CREATE POLICY "Users can view all rooms" ON public.game_rooms FOR SELECT USING (true);
CREATE POLICY "Users can create rooms" ON public.game_rooms FOR INSERT WITH CHECK (auth.uid() = host_id);
CREATE POLICY "Hosts can update own rooms" ON public.game_rooms FOR UPDATE USING (auth.uid() = host_id);
CREATE POLICY "Users can join rooms" ON public.game_rooms FOR UPDATE USING (
  auth.uid() = guest_id OR
  (auth.uid() = host_id AND status = 'waiting')
);
CREATE POLICY "Hosts can delete own rooms" ON public.game_rooms FOR DELETE USING (auth.uid() = host_id);
```

7. 点击右下角的 **"Run"** 按钮
8. 等待执行成功（显示 "Success. No rows returned"）
9. 刷新游戏页面

### 方法 2：运行完整的数据库初始化脚本

如果您需要完整的功能（包括用户数据、排行榜等）：

1. 访问 https://supabase.com/dashboard
2. 登录您的账户
3. 选择您的项目
4. 点击左侧菜单的 **"SQL Editor"**
5. 点击 **"New query"**
6. 打开项目中的 `database/database_init.sql` 文件
7. 复制文件中的所有内容
8. 粘贴到SQL编辑器中
9. 点击 **"Run"** 按钮
10. 等待执行成功
11. 刷新游戏页面

## 验证安装

执行完SQL脚本后，验证表是否创建成功：

1. 在Supabase控制台，点击左侧菜单的 **"Table Editor"**
2. 查找 `game_rooms` 表
3. 如果存在，说明创建成功

## 测试联机功能

1. 刷新游戏页面
2. 检查浏览器控制台是否还有 `Could not find table 'public.game_rooms'` 错误
3. 如果没有错误，联机功能已就绪
4. 点击"在线对战"按钮测试创建房间功能

## 常见问题

### Q: 执行SQL脚本时提示权限错误

**A**: 确保您使用的是项目所有者账户登录

### Q: 表已创建但仍显示404错误

**A**: 尝试刷新浏览器或清除缓存，然后重新加载游戏页面

### Q: 406 Not Acceptable 错误

**A**: 这个错误通常与Supabase的请求限制有关，稍后重试即可

### Q: Tracking Prevention 警告

**A**: 这是浏览器的正常行为，不影响联机功能，可以忽略

## 技术支持

如果仍然遇到问题：

1. 检查Supabase控制台的日志
2. 查看浏览器控制台的详细错误信息
3. 确认Supabase项目配置正确
4. 查看文档 `docs/ONLINE_MODE.md` 了解更多细节
