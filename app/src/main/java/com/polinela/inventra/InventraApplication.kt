package com.polinela.inventra

import android.app.Application
import com.polinela.inventra.data.local.InventraRepository

class InventraApplication : Application() {

    lateinit var repository: InventraRepository
        private set

    override fun onCreate() {
        super.onCreate()
        repository = InventraRepository(this)
    }
}

