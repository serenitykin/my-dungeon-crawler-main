return {
    BasicDungeon = {
        Stages = {
            {
                WaveChoices = {
                    { Weight = 2, Wave = { {EnemyType = "Goblin", Count = 3} } },
                    { Weight = 1, Wave = { {EnemyType = "Goblin", Count = 5} } }
                }
            },
            {
                WaveChoices = {
                    { Weight = 1, Wave = { {EnemyType = "Orc", Count = 4} } }
                }
            },
            {
                Boss = { EnemyType = "GoblinKing", Count = 1 }
            }
        }
    }
}
