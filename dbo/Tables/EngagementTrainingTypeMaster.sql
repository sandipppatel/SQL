CREATE TABLE [dbo].[EngagementTrainingTypeMaster] (
    [EngagementTrainingTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [TrainingTypeName]         VARCHAR (50)     NOT NULL,
    [IsActive]                 BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         NOT NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementTrainingTypeMaster] PRIMARY KEY CLUSTERED ([EngagementTrainingTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

