CREATE TABLE [dbo].[HiringManagerTrainingTxn] (
    [HiringManagerTrainingTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientHiringManagerID]      INT              NOT NULL,
    [TrainingTypeMasterID]       INT              NOT NULL,
    [ConductedDate]              DATETIME         NOT NULL,
    [CompletedDate]              DATETIME         NULL,
    [HasCompleted]               BIT              NOT NULL,
    [TrainingConductedBy]        VARCHAR (100)    NOT NULL,
    [Comments]                   VARCHAR (MAX)    NOT NULL,
    [CreatedDate]                DATETIME         CONSTRAINT [DF_HiringManagerTrainingTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]               DATETIME         NULL,
    [CreatedBy]                  INT              NULL,
    [ModifiedBy]                 INT              NULL,
    [IsVideoTraining]            BIT              CONSTRAINT [DF_HiringManagerTrainingTxn_IsVideoTraining] DEFAULT ((0)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HiringManagerTrainingTxn] PRIMARY KEY CLUSTERED ([HiringManagerTrainingTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_HiringManagerTrainingTxn_ClientHiringManagerMaster] FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID]),
    CONSTRAINT [FK_HiringManagerTrainingTxn_TrainingTypeMaster] FOREIGN KEY ([TrainingTypeMasterID]) REFERENCES [dbo].[TrainingTypeMaster] ([TrainingTypeMasterID])
);


GO

