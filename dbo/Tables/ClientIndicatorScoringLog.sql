CREATE TABLE [dbo].[ClientIndicatorScoringLog] (
    [ClientIndicatorScoringLogID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                    INT              NOT NULL,
    [Source]                      VARCHAR (100)    NULL,
    [UserID]                      INT              NOT NULL,
    [IsCompleted]                 BIT              NOT NULL,
    [StartDate]                   DATETIME         NOT NULL,
    [EndDate]                     DATETIME         NULL,
    [IsActive]                    BIT              CONSTRAINT [DF_ClientIndicatorScoringLog_IsActive] DEFAULT ((0)) NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientIndicatorScoringLogID] PRIMARY KEY CLUSTERED ([ClientIndicatorScoringLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientIndicatorScoringLog_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

