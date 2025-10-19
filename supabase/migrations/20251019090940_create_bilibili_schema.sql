/*
  # B站原型数据库结构

  ## 新建表
  
  ### 1. videos（视频表）
  - `id` (uuid, 主键)
  - `title` (text, 视频标题)
  - `description` (text, 视频简介)
  - `cover_url` (text, 封面图链接)
  - `video_url` (text, 视频链接)
  - `duration` (integer, 视频时长秒数)
  - `category` (text, 分区)
  - `views` (bigint, 播放量)
  - `likes` (bigint, 点赞数)
  - `coins` (bigint, 投币数)
  - `favorites` (bigint, 收藏数)
  - `shares` (bigint, 分享数)
  - `author_id` (uuid, UP主ID)
  - `author_name` (text, UP主名称)
  - `author_avatar` (text, UP主头像)
  - `created_at` (timestamptz, 上传时间)
  - `updated_at` (timestamptz, 更新时间)
  
  ### 2. comments（评论表）
  - `id` (uuid, 主键)
  - `video_id` (uuid, 视频ID)
  - `user_id` (uuid, 用户ID)
  - `user_name` (text, 用户名)
  - `user_avatar` (text, 用户头像)
  - `content` (text, 评论内容)
  - `likes` (integer, 点赞数)
  - `parent_id` (uuid, 父评论ID，用于回复)
  - `created_at` (timestamptz, 评论时间)
  
  ### 3. categories（分区表）
  - `id` (uuid, 主键)
  - `name` (text, 分区名称)
  - `icon` (text, 分区图标)
  - `order` (integer, 排序)
  
  ## 安全设置
  - 为所有表启用行级安全 (RLS)
  - 视频表：允许所有人查看，仅认证用户可创建
  - 评论表：允许所有人查看，仅认证用户可创建和修改自己的评论
  - 分区表：允许所有人查看
*/

-- 创建视频表
CREATE TABLE IF NOT EXISTS videos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text DEFAULT '',
  cover_url text NOT NULL,
  video_url text NOT NULL,
  duration integer DEFAULT 0,
  category text NOT NULL,
  views bigint DEFAULT 0,
  likes bigint DEFAULT 0,
  coins bigint DEFAULT 0,
  favorites bigint DEFAULT 0,
  shares bigint DEFAULT 0,
  author_id uuid,
  author_name text NOT NULL,
  author_avatar text DEFAULT '',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- 创建评论表
CREATE TABLE IF NOT EXISTS comments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  video_id uuid NOT NULL REFERENCES videos(id) ON DELETE CASCADE,
  user_id uuid,
  user_name text NOT NULL,
  user_avatar text DEFAULT '',
  content text NOT NULL,
  likes integer DEFAULT 0,
  parent_id uuid REFERENCES comments(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now()
);

-- 创建分区表
CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  icon text DEFAULT '',
  "order" integer DEFAULT 0
);

-- 创建索引以提高查询性能
CREATE INDEX IF NOT EXISTS idx_videos_category ON videos(category);
CREATE INDEX IF NOT EXISTS idx_videos_created_at ON videos(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_videos_views ON videos(views DESC);
CREATE INDEX IF NOT EXISTS idx_comments_video_id ON comments(video_id);
CREATE INDEX IF NOT EXISTS idx_comments_parent_id ON comments(parent_id);

-- 启用行级安全
ALTER TABLE videos ENABLE ROW LEVEL SECURITY;
ALTER TABLE comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;

-- 视频表RLS策略：所有人可查看
CREATE POLICY "Anyone can view videos"
  ON videos FOR SELECT
  TO public
  USING (true);

-- 视频表RLS策略：认证用户可创建
CREATE POLICY "Authenticated users can create videos"
  ON videos FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- 视频表RLS策略：作者可更新自己的视频
CREATE POLICY "Authors can update own videos"
  ON videos FOR UPDATE
  TO authenticated
  USING (auth.uid() = author_id)
  WITH CHECK (auth.uid() = author_id);

-- 评论表RLS策略：所有人可查看
CREATE POLICY "Anyone can view comments"
  ON comments FOR SELECT
  TO public
  USING (true);

-- 评论表RLS策略：认证用户可创建评论
CREATE POLICY "Authenticated users can create comments"
  ON comments FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- 评论表RLS策略：用户可更新自己的评论
CREATE POLICY "Users can update own comments"
  ON comments FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- 评论表RLS策略：用户可删除自己的评论
CREATE POLICY "Users can delete own comments"
  ON comments FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- 分区表RLS策略：所有人可查看
CREATE POLICY "Anyone can view categories"
  ON categories FOR SELECT
  TO public
  USING (true);

-- 插入初始分区数据
INSERT INTO categories (name, icon, "order") VALUES
  ('动画', '🎬', 1),
  ('番剧', '📺', 2),
  ('国创', '🎨', 3),
  ('音乐', '🎵', 4),
  ('舞蹈', '💃', 5),
  ('游戏', '🎮', 6),
  ('知识', '📚', 7),
  ('科技', '💻', 8),
  ('运动', '⚽', 9),
  ('汽车', '🚗', 10),
  ('生活', '🏠', 11),
  ('美食', '🍜', 12),
  ('动物', '🐱', 13),
  ('鬼畜', '😈', 14),
  ('时尚', '👗', 15),
  ('娱乐', '🎪', 16)
ON CONFLICT (name) DO NOTHING;

-- 插入示例视频数据
INSERT INTO videos (title, description, cover_url, video_url, duration, category, views, likes, author_name, author_avatar) VALUES
  ('【动画MAD】震撼心灵的动画剪辑', '精选动画片段混剪，燃爆全场！', 'https://images.pexels.com/photos/7991579/pexels-photo-7991579.jpeg?auto=compress&cs=tinysrgb&w=800', 'https://example.com/video1.mp4', 245, '动画', 152000, 8900, 'UP主小明', 'https://images.pexels.com/photos/1239291/pexels-photo-1239291.jpeg?auto=compress&cs=tinysrgb&w=200'),
  ('【游戏解说】最新游戏试玩体验', '带你体验最新热门游戏，超级好玩！', 'https://images.pexels.com/photos/7915437/pexels-photo-7915437.jpeg?auto=compress&cs=tinysrgb&w=800', 'https://example.com/video2.mp4', 1580, '游戏', 523000, 25600, '游戏解说君', 'https://images.pexels.com/photos/1181686/pexels-photo-1181686.jpeg?auto=compress&cs=tinysrgb&w=200'),
  ('【音乐】超燃BGM合集，工作学习必备', '精选各种热血BGM，让你效率翻倍', 'https://images.pexels.com/photos/1763075/pexels-photo-1763075.jpeg?auto=compress&cs=tinysrgb&w=800', 'https://example.com/video3.mp4', 1820, '音乐', 892000, 45200, '音乐分享者', 'https://images.pexels.com/photos/1181690/pexels-photo-1181690.jpeg?auto=compress&cs=tinysrgb&w=200'),
  ('【科技】手机选购指南2025', '最全面的手机选购攻略，不踩坑！', 'https://images.pexels.com/photos/788946/pexels-photo-788946.jpeg?auto=compress&cs=tinysrgb&w=800', 'https://example.com/video4.mp4', 892, '科技', 234000, 12800, '科技达人', 'https://images.pexels.com/photos/1181391/pexels-photo-1181391.jpeg?auto=compress&cs=tinysrgb&w=200'),
  ('【美食】教你做超简单的家常菜', '零基础也能学会的美味料理', 'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=800', 'https://example.com/video5.mp4', 456, '美食', 678000, 38900, '厨房小白', 'https://images.pexels.com/photos/1181519/pexels-photo-1181519.jpeg?auto=compress&cs=tinysrgb&w=200'),
  ('【知识】十分钟了解量子力学', '用最简单的方式讲解复杂物理', 'https://images.pexels.com/photos/8923659/pexels-photo-8923659.jpeg?auto=compress&cs=tinysrgb&w=800', 'https://example.com/video6.mp4', 623, '知识', 445000, 22100, '知识科普', 'https://images.pexels.com/photos/1181424/pexels-photo-1181424.jpeg?auto=compress&cs=tinysrgb&w=200'),
  ('【生活】极简生活改造，房间大变样', '跟着我一起打造舒适的生活空间', 'https://images.pexels.com/photos/1648776/pexels-photo-1648776.jpeg?auto=compress&cs=tinysrgb&w=800', 'https://example.com/video7.mp4', 734, '生活', 334000, 18700, '生活家', 'https://images.pexels.com/photos/1181562/pexels-photo-1181562.jpeg?auto=compress&cs=tinysrgb&w=200'),
  ('【舞蹈】热门舞蹈教学，包教包会', '分解动作详细教学，轻松学会', 'https://images.pexels.com/photos/3756165/pexels-photo-3756165.jpeg?auto=compress&cs=tinysrgb&w=800', 'https://example.com/video8.mp4', 512, '舞蹈', 567000, 31200, '舞蹈老师', 'https://images.pexels.com/photos/1181414/pexels-photo-1181414.jpeg?auto=compress&cs=tinysrgb&w=200')
ON CONFLICT DO NOTHING;