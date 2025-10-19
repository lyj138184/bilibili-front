import { defineStore } from 'pinia'
import { ref } from 'vue'
import { supabase } from '../lib/supabase'
import type { User } from '@supabase/supabase-js'

export const useUserStore = defineStore('user', () => {
  const user = ref<User | null>(null)
  const loading = ref(false)

  const initUser = async () => {
    const { data } = await supabase.auth.getSession()
    user.value = data.session?.user ?? null
  }

  const signIn = async (email: string, password: string) => {
    loading.value = true
    const { data, error } = await supabase.auth.signInWithPassword({
      email,
      password,
    })
    loading.value = false
    if (error) throw error
    user.value = data.user
    return data
  }

  const signUp = async (email: string, password: string) => {
    loading.value = true
    const { data, error } = await supabase.auth.signUp({
      email,
      password,
    })
    loading.value = false
    if (error) throw error
    user.value = data.user
    return data
  }

  const signOut = async () => {
    loading.value = true
    const { error } = await supabase.auth.signOut()
    loading.value = false
    if (error) throw error
    user.value = null
  }

  return {
    user,
    loading,
    initUser,
    signIn,
    signUp,
    signOut,
  }
})
