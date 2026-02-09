CREATE TABLE [dbo].[CandidateNotificationOnOff] (
    [CandidateNotificationOnOffID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [IsOn]                         BIT              CONSTRAINT [DF_CandidateNotificationOnOff_IsOn] DEFAULT ((1)) NOT NULL,
    [OnDatetime]                   DATETIME         NOT NULL,
    [OffDatetime]                  DATETIME         NULL,
    [CandidateID]                  INT              NOT NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_CandidateNotificationOnOff_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsIdentifor]                  BIT              CONSTRAINT [DF_CandidateNotificationOnOff_IsIdentifor] DEFAULT ((0)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateNotificationOnOff] PRIMARY KEY CLUSTERED ([CandidateNotificationOnOffID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateNotificationOnOff_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_IsO_CandidateID]
    ON [dbo].[CandidateNotificationOnOff]([CandidateID] ASC, [IsOn] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

