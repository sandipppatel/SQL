CREATE TABLE [dbo].[ClientTrainingRequiredTxn] (
    [ClientTrainingRequiredTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                    INT              NOT NULL,
    [TrainingTypeMasterID]        INT              NOT NULL,
    [CreatedDate]                 DATETIME         CONSTRAINT [DF_ClientTrainingTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]                DATETIME         NULL,
    [CreatedBy]                   INT              NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [IsActive]                    BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientTrainingTxn] PRIMARY KEY CLUSTERED ([ClientTrainingRequiredTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientTrainingTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientTrainingTxn_TrainingTypeMaster] FOREIGN KEY ([TrainingTypeMasterID]) REFERENCES [dbo].[TrainingTypeMaster] ([TrainingTypeMasterID])
);


GO

