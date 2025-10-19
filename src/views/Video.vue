<template>
  <div class="video-page">
    <div v-if="loading" class="loading">
      <div class="spinner"></div>
      <p>加载中...</p>
    </div>

    <div v-else-if="video" class="video-content">
      <div class="video-main">
        <div class="video-player">
          <div class="player-placeholder">
            <svg viewBox="0 0 24 24" fill="currentColor">
              <path d="M8 5v14l11-7z"/>
            </svg>
            <p>视频播放器</p>
          </div>
        </div>

        <div class="video-info-section">
          <h1 class="video-title">{{ video.title }}</h1>

          <div class="video-stats-bar">
            <div class="stats-left">
              <span class="stat-item">
                <svg viewBox="0 0 24 24" fill="currentColor">
                  <path d="M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z"/>
                </svg>
                {{ formatViews(video.views) }}
              </span>
              <span class="stat-item">{{ formatDate(video.created_at) }}</span>
            </div>

            <div class="stats-right">
              <button class="action-btn" @click="handleLike">
                <svg viewBox="0 0 24 24" fill="currentColor">
                  <path d="M1 21h4V9H1v12zm22-11c0-1.1-.9-2-2-2h-6.31l.95-4.57.03-.32c0-.41-.17-.79-.44-1.06L14.17 1 7.59 7.59C7.22 7.95 7 8.45 7 9v10c0 1.1.9 2 2 2h9c.83 0 1.54-.5 1.84-1.22l3.02-7.05c.09-.23.14-.47.14-.73v-2z"/>
                </svg>
                <span>{{ formatNumber(video.likes) }}</span>
              </button>

              <button class="action-btn" @click="handleCoin">
                <svg viewBox="0 0 24 24" fill="currentColor">
                  <circle cx="12" cy="12" r="10"/>
                </svg>
                <span>{{ formatNumber(video.coins) }}</span>
              </button>

              <button class="action-btn" @click="handleFavorite">
                <svg viewBox="0 0 24 24" fill="currentColor">
                  <path d="M17 3H7c-1.1 0-1.99.9-1.99 2L5 21l7-3 7 3V5c0-1.1-.9-2-2-2z"/>
                </svg>
                <span>{{ formatNumber(video.favorites) }}</span>
              </button>

              <button class="action-btn" @click="handleShare">
                <svg viewBox="0 0 24 24" fill="currentColor">
                  <path d="M18 16.08c-.76 0-1.44.3-1.96.77L8.91 12.7c.05-.23.09-.46.09-.7s-.04-.47-.09-.7l7.05-4.11c.54.5 1.25.81 2.04.81 1.66 0 3-1.34 3-3s-1.34-3-3-3-3 1.34-3 3c0 .24.04.47.09.7L8.04 9.81C7.5 9.31 6.79 9 6 9c-1.66 0-3 1.34-3 3s1.34 3 3 3c.79 0 1.5-.31 2.04-.81l7.12 4.16c-.05.21-.08.43-.08.65 0 1.61 1.31 2.92 2.92 2.92 1.61 0 2.92-1.31 2.92-2.92s-1.31-2.92-2.92-2.92z"/>
                </svg>
                <span>{{ formatNumber(video.shares) }}</span>
              </button>
            </div>
          </div>

          <div class="author-section">
            <img :src="video.author_avatar" :alt="video.author_name" class="author-avatar" />
            <div class="author-info">
              <div class="author-name">{{ video.author_name }}</div>
            </div>
            <button class="follow-btn">+ 关注</button>
          </div>

          <div class="video-description">
            <p>{{ video.description }}</p>
          </div>
        </div>

        <div class="comment-section">
          <h3 class="comment-header">
            评论 <span class="comment-count">{{ comments.length }}</span>
          </h3>

          <div v-if="userStore.user" class="comment-input-box">
            <img :src="userAvatar" alt="头像" class="comment-avatar" />
            <div class="comment-input-wrapper">
              <textarea
                v-model="newComment"
                placeholder="发一条友善的评论"
                class="comment-input"
                rows="3"
              />
              <div class="comment-actions">
                <button
                  class="submit-comment-btn"
                  @click="submitComment"
                  :disabled="!newComment.trim() || submitting"
                >
                  {{ submitting ? '发送中...' : '发表评论' }}
                </button>
              </div>
            </div>
          </div>

          <div v-else class="login-prompt">
            <p>登录后才能评论哦~</p>
          </div>

          <div class="comment-list">
            <div v-for="comment in comments" :key="comment.id" class="comment-item">
              <img :src="comment.user_avatar" :alt="comment.user_name" class="comment-avatar" />
              <div class="comment-content">
                <div class="comment-user">{{ comment.user_name }}</div>
                <div class="comment-text">{{ comment.content }}</div>
                <div class="comment-meta">
                  <span class="comment-date">{{ formatDate(comment.created_at) }}</span>
                  <button class="comment-like">
                    <svg viewBox="0 0 24 24" fill="currentColor">
                      <path d="M1 21h4V9H1v12zm22-11c0-1.1-.9-2-2-2h-6.31l.95-4.57.03-.32c0-.41-.17-.79-.44-1.06L14.17 1 7.59 7.59C7.22 7.95 7 8.45 7 9v10c0 1.1.9 2 2 2h9c.83 0 1.54-.5 1.84-1.22l3.02-7.05c.09-.23.14-.47.14-.73v-2z"/>
                    </svg>
                    <span>{{ comment.likes }}</span>
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div class="video-sidebar">
        <h3 class="sidebar-title">相关推荐</h3>
        <div class="related-videos">
          <router-link
            v-for="relatedVideo in relatedVideos"
            :key="relatedVideo.id"
            :to="`/video/${relatedVideo.id}`"
            class="related-video-item"
          >
            <img :src="relatedVideo.cover_url" :alt="relatedVideo.title" class="related-video-cover" />
            <div class="related-video-info">
              <h4 class="related-video-title">{{ relatedVideo.title }}</h4>
              <p class="related-video-author">{{ relatedVideo.author_name }}</p>
              <p class="related-video-stats">{{ formatViews(relatedVideo.views) }}次观看</p>
            </div>
          </router-link>
        </div>
      </div>
    </div>

    <div v-else class="error">
      <p>视频不存在</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import { supabase } from '../lib/supabase'
import { useUserStore } from '../stores/user'

const route = useRoute()
const userStore = useUserStore()

const video = ref<any>(null)
const comments = ref<any[]>([])
const relatedVideos = ref<any[]>([])
const loading = ref(true)
const newComment = ref('')
const submitting = ref(false)

const userAvatar = 'https://images.pexels.com/photos/1239291/pexels-photo-1239291.jpeg?auto=compress&cs=tinysrgb&w=100'

const formatViews = (views: number): string => {
  if (views >= 10000) {
    return `${(views / 10000).toFixed(1)}万`
  }
  return views.toString()
}

const formatNumber = (num: number): string => {
  if (num >= 10000) {
    return `${(num / 10000).toFixed(1)}万`
  }
  return num.toString()
}

const formatDate = (date: string): string => {
  const now = new Date()
  const uploadDate = new Date(date)
  const diff = now.getTime() - uploadDate.getTime()
  const days = Math.floor(diff / (1000 * 60 * 60 * 24))

  if (days === 0) return '今天'
  if (days === 1) return '昨天'
  if (days < 7) return `${days}天前`
  if (days < 30) return `${Math.floor(days / 7)}周前`
  if (days < 365) return `${Math.floor(days / 30)}月前`
  return `${Math.floor(days / 365)}年前`
}

const fetchVideo = async () => {
  loading.value = true
  const videoId = route.params.id

  const { data, error } = await supabase
    .from('videos')
    .select('*')
    .eq('id', videoId)
    .maybeSingle()

  if (error) {
    console.error('获取视频失败:', error)
  } else {
    video.value = data
    if (data) {
      await Promise.all([
        updateViews(videoId as string),
        fetchComments(videoId as string),
        fetchRelatedVideos(data.category)
      ])
    }
  }

  loading.value = false
}

const updateViews = async (videoId: string) => {
  const { error } = await supabase.rpc('increment_views', { video_id: videoId })

  if (error) {
    await supabase
      .from('videos')
      .update({ views: (video.value?.views || 0) + 1 })
      .eq('id', videoId)
  }
}

const fetchComments = async (videoId: string) => {
  const { data, error } = await supabase
    .from('comments')
    .select('*')
    .eq('video_id', videoId)
    .is('parent_id', null)
    .order('created_at', { ascending: false })

  if (error) {
    console.error('获取评论失败:', error)
  } else {
    comments.value = data || []
  }
}

const fetchRelatedVideos = async (category: string) => {
  const { data, error } = await supabase
    .from('videos')
    .select('*')
    .eq('category', category)
    .neq('id', route.params.id)
    .limit(10)

  if (error) {
    console.error('获取相关视频失败:', error)
  } else {
    relatedVideos.value = data || []
  }
}

const submitComment = async () => {
  if (!newComment.value.trim() || !userStore.user) return

  submitting.value = true

  const { error } = await supabase
    .from('comments')
    .insert({
      video_id: route.params.id,
      user_id: userStore.user.id,
      user_name: userStore.user.email?.split('@')[0] || '用户',
      user_avatar: userAvatar,
      content: newComment.value.trim(),
    })

  if (error) {
    console.error('发表评论失败:', error)
    alert('发表评论失败，请重试')
  } else {
    newComment.value = ''
    await fetchComments(route.params.id as string)
  }

  submitting.value = false
}

const handleLike = () => {
  console.log('点赞')
}

const handleCoin = () => {
  console.log('投币')
}

const handleFavorite = () => {
  console.log('收藏')
}

const handleShare = () => {
  console.log('分享')
}

onMounted(() => {
  fetchVideo()
})

watch(() => route.params.id, () => {
  if (route.name === 'video') {
    fetchVideo()
  }
})
</script>

<style scoped>
.video-page {
  padding: 24px;
  background: #f4f5f7;
  min-height: calc(100vh - 64px);
}

.loading,
.error {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 80px 20px;
  color: #61666d;
}

.spinner {
  width: 48px;
  height: 48px;
  border: 4px solid #f1f2f3;
  border-top-color: #00a1d6;
  border-radius: 50%;
  animation: spin 1s linear infinite;
  margin-bottom: 16px;
}

@keyframes spin {
  to {
    transform: rotate(360deg);
  }
}

.video-content {
  max-width: 1600px;
  margin: 0 auto;
  display: grid;
  grid-template-columns: 1fr 360px;
  gap: 24px;
}

.video-main {
  background: white;
  border-radius: 12px;
  overflow: hidden;
}

.video-player {
  width: 100%;
  aspect-ratio: 16/9;
  background: #000;
}

.player-placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  color: white;
}

.player-placeholder svg {
  width: 80px;
  height: 80px;
  margin-bottom: 16px;
  opacity: 0.5;
}

.video-info-section {
  padding: 24px;
}

.video-title {
  margin: 0 0 16px 0;
  font-size: 20px;
  font-weight: 600;
  color: #18191c;
  line-height: 1.4;
}

.video-stats-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 0;
  border-bottom: 1px solid #e3e5e7;
  margin-bottom: 16px;
}

.stats-left {
  display: flex;
  align-items: center;
  gap: 16px;
  color: #61666d;
  font-size: 14px;
}

.stat-item {
  display: flex;
  align-items: center;
  gap: 6px;
}

.stat-item svg {
  width: 18px;
  height: 18px;
}

.stats-right {
  display: flex;
  gap: 12px;
}

.action-btn {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 8px 16px;
  border: 1px solid #e3e5e7;
  background: white;
  border-radius: 6px;
  color: #18191c;
  font-size: 14px;
  cursor: pointer;
  transition: all 0.3s;
}

.action-btn:hover {
  background: #f1f2f3;
  border-color: #00a1d6;
  color: #00a1d6;
}

.action-btn svg {
  width: 18px;
  height: 18px;
}

.author-section {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 16px 0;
  border-bottom: 1px solid #e3e5e7;
  margin-bottom: 16px;
}

.author-avatar {
  width: 48px;
  height: 48px;
  border-radius: 50%;
}

.author-info {
  flex: 1;
}

.author-name {
  font-size: 16px;
  font-weight: 500;
  color: #18191c;
}

.follow-btn {
  padding: 8px 24px;
  border: none;
  background: #00a1d6;
  color: white;
  border-radius: 6px;
  font-size: 14px;
  cursor: pointer;
  transition: background 0.3s;
}

.follow-btn:hover {
  background: #00b5e5;
}

.video-description {
  color: #61666d;
  font-size: 14px;
  line-height: 1.6;
}

.comment-section {
  padding: 24px;
  border-top: 1px solid #e3e5e7;
}

.comment-header {
  margin: 0 0 24px 0;
  font-size: 18px;
  color: #18191c;
}

.comment-count {
  color: #61666d;
  font-weight: normal;
}

.comment-input-box {
  display: flex;
  gap: 12px;
  margin-bottom: 24px;
}

.comment-avatar {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  flex-shrink: 0;
}

.comment-input-wrapper {
  flex: 1;
}

.comment-input {
  width: 100%;
  padding: 12px;
  border: 1px solid #e3e5e7;
  border-radius: 8px;
  font-size: 14px;
  font-family: inherit;
  resize: vertical;
  outline: none;
  transition: border-color 0.3s;
  box-sizing: border-box;
}

.comment-input:focus {
  border-color: #00a1d6;
}

.comment-actions {
  display: flex;
  justify-content: flex-end;
  margin-top: 12px;
}

.submit-comment-btn {
  padding: 8px 24px;
  border: none;
  background: #00a1d6;
  color: white;
  border-radius: 6px;
  font-size: 14px;
  cursor: pointer;
  transition: background 0.3s;
}

.submit-comment-btn:hover:not(:disabled) {
  background: #00b5e5;
}

.submit-comment-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.login-prompt {
  padding: 24px;
  text-align: center;
  background: #f1f2f3;
  border-radius: 8px;
  color: #61666d;
  margin-bottom: 24px;
}

.comment-list {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.comment-item {
  display: flex;
  gap: 12px;
}

.comment-content {
  flex: 1;
}

.comment-user {
  font-size: 14px;
  font-weight: 500;
  color: #61666d;
  margin-bottom: 6px;
}

.comment-text {
  font-size: 14px;
  color: #18191c;
  line-height: 1.6;
  margin-bottom: 8px;
}

.comment-meta {
  display: flex;
  align-items: center;
  gap: 16px;
  font-size: 12px;
  color: #9499a0;
}

.comment-like {
  display: flex;
  align-items: center;
  gap: 4px;
  border: none;
  background: transparent;
  color: #9499a0;
  cursor: pointer;
  transition: color 0.3s;
}

.comment-like:hover {
  color: #00a1d6;
}

.comment-like svg {
  width: 16px;
  height: 16px;
}

.video-sidebar {
  background: white;
  border-radius: 12px;
  padding: 16px;
  height: fit-content;
}

.sidebar-title {
  margin: 0 0 16px 0;
  font-size: 16px;
  color: #18191c;
}

.related-videos {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.related-video-item {
  display: flex;
  gap: 12px;
  text-decoration: none;
  color: inherit;
  padding: 8px;
  border-radius: 8px;
  transition: background 0.3s;
}

.related-video-item:hover {
  background: #f1f2f3;
}

.related-video-cover {
  width: 160px;
  height: 90px;
  object-fit: cover;
  border-radius: 6px;
  flex-shrink: 0;
}

.related-video-info {
  flex: 1;
  min-width: 0;
}

.related-video-title {
  margin: 0 0 6px 0;
  font-size: 14px;
  font-weight: 500;
  color: #18191c;
  line-height: 1.3;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.related-video-author,
.related-video-stats {
  margin: 0;
  font-size: 12px;
  color: #9499a0;
}

@media (max-width: 1200px) {
  .video-content {
    grid-template-columns: 1fr;
  }

  .video-sidebar {
    margin-top: 0;
  }

  .related-videos {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
    gap: 16px;
  }
}

@media (max-width: 768px) {
  .video-page {
    padding: 0;
  }

  .video-main {
    border-radius: 0;
  }

  .video-info-section,
  .comment-section {
    padding: 16px;
  }

  .stats-right {
    flex-wrap: wrap;
  }

  .action-btn {
    padding: 6px 12px;
    font-size: 12px;
  }

  .related-video-cover {
    width: 120px;
    height: 68px;
  }
}
</style>
