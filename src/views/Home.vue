<template>
  <div class="home">
    <div class="category-tabs">
      <button
        v-for="category in categories"
        :key="category.id"
        :class="['category-tab', { active: selectedCategory === category.name }]"
        @click="selectCategory(category.name)"
      >
        <span class="category-icon">{{ category.icon }}</span>
        <span>{{ category.name }}</span>
      </button>
    </div>

    <div v-if="loading" class="loading">
      <div class="spinner"></div>
      <p>加载中...</p>
    </div>

    <div v-else class="video-grid">
      <VideoCard v-for="video in filteredVideos" :key="video.id" :video="video" />
    </div>

    <div v-if="!loading && filteredVideos.length === 0" class="empty">
      <p>暂无视频</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { supabase } from '../lib/supabase'
import VideoCard from '../components/VideoCard.vue'

interface Video {
  id: string
  title: string
  description: string
  cover_url: string
  video_url: string
  duration: number
  category: string
  views: number
  likes: number
  author_name: string
  author_avatar: string
  created_at: string
}

interface Category {
  id: string
  name: string
  icon: string
  order: number
}

const videos = ref<Video[]>([])
const categories = ref<Category[]>([])
const selectedCategory = ref('全部')
const loading = ref(true)

const filteredVideos = computed(() => {
  if (selectedCategory.value === '全部') {
    return videos.value
  }
  return videos.value.filter(v => v.category === selectedCategory.value)
})

const selectCategory = (name: string) => {
  selectedCategory.value = name
}

const fetchCategories = async () => {
  const { data, error } = await supabase
    .from('categories')
    .select('*')
    .order('order', { ascending: true })

  if (error) {
    console.error('获取分区失败:', error)
    return
  }

  categories.value = [
    { id: 'all', name: '全部', icon: '🏠', order: 0 },
    ...(data || [])
  ]
}

const fetchVideos = async () => {
  loading.value = true
  const { data, error } = await supabase
    .from('videos')
    .select('*')
    .order('created_at', { ascending: false })

  if (error) {
    console.error('获取视频失败:', error)
  } else {
    videos.value = data || []
  }

  loading.value = false
}

onMounted(async () => {
  await Promise.all([fetchCategories(), fetchVideos()])
})
</script>

<style scoped>
.home {
  padding: 24px;
}

.category-tabs {
  display: flex;
  gap: 12px;
  margin-bottom: 24px;
  overflow-x: auto;
  padding-bottom: 8px;
  scrollbar-width: thin;
}

.category-tabs::-webkit-scrollbar {
  height: 6px;
}

.category-tabs::-webkit-scrollbar-thumb {
  background: #e3e5e7;
  border-radius: 3px;
}

.category-tab {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 8px 16px;
  border: none;
  background: #f1f2f3;
  border-radius: 20px;
  color: #61666d;
  font-size: 14px;
  cursor: pointer;
  white-space: nowrap;
  transition: all 0.3s;
}

.category-tab:hover {
  background: #e3e5e7;
}

.category-tab.active {
  background: #00a1d6;
  color: white;
}

.category-icon {
  font-size: 16px;
}

.video-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 24px;
}

.loading {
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

.empty {
  text-align: center;
  padding: 80px 20px;
  color: #9499a0;
  font-size: 14px;
}

@media (max-width: 768px) {
  .home {
    padding: 16px;
  }

  .video-grid {
    grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
    gap: 16px;
  }
}
</style>
