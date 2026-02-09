CREATE TABLE [dbo].[LAIPopulationScore] (
    [LAIPopulationScoreID]  INT              IDENTITY (1, 1) NOT NULL,
    [PopulationGreaterThan] INT              NOT NULL,
    [Score]                 DECIMAL (5, 2)   NOT NULL,
    [Remarks]               VARCHAR (500)    NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [CreatedBy]             INT              NOT NULL,
    [ModifiedDate]          DATETIME         NULL,
    [ModifiedBy]            INT              NULL,
    [IsActive]              BIT              CONSTRAINT [DF_LAIPopulationScore_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_LAIPopulationScore] PRIMARY KEY CLUSTERED ([LAIPopulationScoreID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

