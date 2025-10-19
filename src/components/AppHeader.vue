<template>
  <header class="app-header">
    <div class="header-content">
      <div class="header-left">
        <router-link to="/" class="logo">
          <svg class="logo-icon" viewBox="0 0 24 24" fill="currentColor">
            <path d="M17.813 4.653h.854c1.51.054 2.769.578 3.773 1.574 1.004.995 1.524 2.249 1.56 3.76v7.36c-.036 1.51-.556 2.769-1.56 3.773s-2.262 1.524-3.773 1.56H5.333c-1.51-.036-2.769-.556-3.773-1.56S.036 18.858 0 17.347v-7.36c.036-1.511.556-2.765 1.56-3.76 1.004-.996 2.262-1.52 3.773-1.574h.774l-1.174-1.12a1.234 1.234 0 0 1-.373-.906c0-.356.124-.658.373-.907l.027-.027c.267-.249.573-.373.92-.373.347 0 .653.124.92.373L9.653 4.44c.071.071.134.142.187.213h4.267a.836.836 0 0 1 .16-.213l2.853-2.747c.267-.249.573-.373.92-.373.347 0 .662.151.929.4.267.249.391.551.391.907 0 .355-.124.657-.373.906zM5.333 7.24c-.746.018-1.373.276-1.88.773-.506.498-.769 1.13-.786 1.894v7.52c.017.764.28 1.395.786 1.893.507.498 1.134.756 1.88.773h13.334c.746-.017 1.373-.275 1.88-.773.506-.498.769-1.129.786-1.893v-7.52c-.017-.765-.28-1.396-.786-1.894-.507-.497-1.134-.755-1.88-.773zM8 11.107c.373 0 .684.124.933.373.25.249.383.569.4.96v1.173c-.017.391-.15.711-.4.96-.249.25-.56.374-.933.374s-.684-.125-.933-.374c-.25-.249-.383-.569-.4-.96V12.44c0-.373.129-.689.386-.947.258-.257.574-.386.947-.386zm8 0c.373 0 .684.124.933.373.25.249.383.569.4.96v1.173c-.017.391-.15.711-.4.96-.249.25-.56.374-.933.374s-.684-.125-.933-.374c-.25-.249-.383-.569-.4-.96V12.44c.017-.391.15-.711.4-.96.249-.249.56-.373.933-.373Z"/>
          </svg>
          <span class="logo-text">哔哩哔哩</span>
        </router-link>
      </div>

      <div class="header-center">
        <div class="search-box">
          <input
            type="text"
            class="search-input"
            placeholder="搜索视频、番剧、UP主或AV号"
            v-model="searchQuery"
            @keyup.enter="handleSearch"
          />
          <button class="search-btn" @click="handleSearch">
            <svg viewBox="0 0 24 24" fill="currentColor">
              <path d="M15.5 14h-.79l-.28-.27A6.471 6.471 0 0 0 16 9.5 6.5 6.5 0 1 0 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z"/>
            </svg>
          </button>
        </div>
      </div>

      <div class="header-right">
        <button class="upload-btn">
          <svg viewBox="0 0 24 24" fill="currentColor">
            <path d="M9 16h6v-6h4l-7-7-7 7h4v6zm-4 2h14v2H5v-2z"/>
          </svg>
          <span>投稿</span>
        </button>

        <button v-if="!userStore.user" class="login-btn" @click="showLogin = true">
          登录
        </button>

        <div v-else class="user-menu">
          <img :src="userAvatar" alt="头像" class="user-avatar" @click="toggleUserMenu" />
          <div v-if="showUserMenu" class="user-dropdown">
            <div class="user-info">
              <span>{{ userStore.user.email }}</span>
            </div>
            <button @click="handleLogout" class="logout-btn">退出登录</button>
          </div>
        </div>
      </div>
    </div>

    <div v-if="showLogin" class="login-modal" @click.self="showLogin = false">
      <div class="login-box">
        <h2>{{ isSignUp ? '注册账号' : '登录' }}</h2>
        <form @submit.prevent="handleLogin">
          <input
            type="email"
            v-model="loginForm.email"
            placeholder="邮箱"
            required
            class="login-input"
          />
          <input
            type="password"
            v-model="loginForm.password"
            placeholder="密码"
            required
            class="login-input"
          />
          <button type="submit" class="submit-btn" :disabled="userStore.loading">
            {{ isSignUp ? '注册' : '登录' }}
          </button>
        </form>
        <p class="switch-mode">
          {{ isSignUp ? '已有账号？' : '还没有账号？' }}
          <a @click="isSignUp = !isSignUp">{{ isSignUp ? '立即登录' : '立即注册' }}</a>
        </p>
      </div>
    </div>
  </header>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '../stores/user'

const router = useRouter()
const userStore = useUserStore()

const searchQuery = ref('')
const showLogin = ref(false)
const showUserMenu = ref(false)
const isSignUp = ref(false)
const loginForm = ref({
  email: '',
  password: '',
})

const userAvatar = 'https://images.pexels.com/photos/1239291/pexels-photo-1239291.jpeg?auto=compress&cs=tinysrgb&w=100'

const handleSearch = () => {
  if (searchQuery.value.trim()) {
    console.log('搜索:', searchQuery.value)
  }
}

const handleLogin = async () => {
  try {
    if (isSignUp.value) {
      await userStore.signUp(loginForm.value.email, loginForm.value.password)
    } else {
      await userStore.signIn(loginForm.value.email, loginForm.value.password)
    }
    showLogin.value = false
    loginForm.value = { email: '', password: '' }
  } catch (error) {
    console.error('登录失败:', error)
    alert(isSignUp.value ? '注册失败，请重试' : '登录失败，请检查邮箱和密码')
  }
}

const toggleUserMenu = () => {
  showUserMenu.value = !showUserMenu.value
}

const handleLogout = async () => {
  await userStore.signOut()
  showUserMenu.value = false
  router.push('/')
}
</script>

<style scoped>
.app-header {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 64px;
  background: #ffffff;
  border-bottom: 1px solid #e3e5e7;
  z-index: 1000;
}

.header-content {
  max-width: 1920px;
  height: 100%;
  margin: 0 auto;
  padding: 0 24px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 24px;
}

.header-left {
  flex-shrink: 0;
}

.logo {
  display: flex;
  align-items: center;
  gap: 8px;
  text-decoration: none;
  color: #00a1d6;
  font-size: 20px;
  font-weight: 600;
}

.logo-icon {
  width: 32px;
  height: 32px;
}

.logo-text {
  font-size: 22px;
}

.header-center {
  flex: 1;
  max-width: 600px;
}

.search-box {
  display: flex;
  align-items: center;
  background: #f1f2f3;
  border-radius: 8px;
  overflow: hidden;
  transition: all 0.3s;
}

.search-box:focus-within {
  background: #ffffff;
  box-shadow: 0 0 0 2px #00a1d6;
}

.search-input {
  flex: 1;
  padding: 10px 16px;
  border: none;
  background: transparent;
  font-size: 14px;
  outline: none;
}

.search-btn {
  padding: 10px 20px;
  border: none;
  background: transparent;
  color: #61666d;
  cursor: pointer;
  transition: color 0.3s;
}

.search-btn:hover {
  color: #00a1d6;
}

.search-btn svg {
  width: 20px;
  height: 20px;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 16px;
  flex-shrink: 0;
}

.upload-btn {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 8px 16px;
  border: none;
  background: #f1f2f3;
  border-radius: 6px;
  color: #18191c;
  font-size: 14px;
  cursor: pointer;
  transition: all 0.3s;
}

.upload-btn:hover {
  background: #e3e5e7;
}

.upload-btn svg {
  width: 18px;
  height: 18px;
}

.login-btn {
  padding: 8px 24px;
  border: 1px solid #00a1d6;
  background: transparent;
  border-radius: 6px;
  color: #00a1d6;
  font-size: 14px;
  cursor: pointer;
  transition: all 0.3s;
}

.login-btn:hover {
  background: #00a1d6;
  color: white;
}

.user-menu {
  position: relative;
}

.user-avatar {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  cursor: pointer;
  transition: transform 0.3s;
}

.user-avatar:hover {
  transform: scale(1.05);
}

.user-dropdown {
  position: absolute;
  top: calc(100% + 8px);
  right: 0;
  width: 200px;
  background: white;
  border-radius: 8px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
  padding: 12px;
  z-index: 100;
}

.user-info {
  padding: 12px;
  border-bottom: 1px solid #e3e5e7;
  margin-bottom: 8px;
  font-size: 14px;
  color: #61666d;
}

.logout-btn {
  width: 100%;
  padding: 8px;
  border: none;
  background: transparent;
  color: #18191c;
  font-size: 14px;
  cursor: pointer;
  border-radius: 4px;
  transition: background 0.3s;
}

.logout-btn:hover {
  background: #f1f2f3;
}

.login-modal {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 2000;
}

.login-box {
  background: white;
  border-radius: 12px;
  padding: 32px;
  width: 90%;
  max-width: 400px;
}

.login-box h2 {
  margin: 0 0 24px 0;
  font-size: 24px;
  color: #18191c;
  text-align: center;
}

.login-input {
  width: 100%;
  padding: 12px 16px;
  border: 1px solid #e3e5e7;
  border-radius: 6px;
  font-size: 14px;
  margin-bottom: 16px;
  outline: none;
  transition: border-color 0.3s;
  box-sizing: border-box;
}

.login-input:focus {
  border-color: #00a1d6;
}

.submit-btn {
  width: 100%;
  padding: 12px;
  border: none;
  background: #00a1d6;
  color: white;
  border-radius: 6px;
  font-size: 14px;
  cursor: pointer;
  transition: background 0.3s;
}

.submit-btn:hover:not(:disabled) {
  background: #00b5e5;
}

.submit-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.switch-mode {
  margin-top: 16px;
  text-align: center;
  font-size: 14px;
  color: #61666d;
}

.switch-mode a {
  color: #00a1d6;
  cursor: pointer;
  text-decoration: none;
}

.switch-mode a:hover {
  text-decoration: underline;
}

@media (max-width: 768px) {
  .header-content {
    padding: 0 16px;
    gap: 12px;
  }

  .logo-text {
    display: none;
  }

  .upload-btn span {
    display: none;
  }
}
</style>
