CREATE TABLE [dbo].[CandidateCampaignLog] (
    [LogID]         INT                IDENTITY (1, 1) NOT NULL,
    [CandidateID]   INT                NOT NULL,
    [CampaignStage] TINYINT            NOT NULL,
    [SentUTC]       DATETIMEOFFSET (3) NULL,
    [QueuedUTC]     DATETIMEOFFSET (3) CONSTRAINT [DF_CandidateCampaignLog_QueuedUTC] DEFAULT (sysdatetimeoffset()) NOT NULL,
    [BrevoMsgID]    NVARCHAR (150)     NULL,
    [Status]        NVARCHAR (25)      DEFAULT ('Queued') NOT NULL,
    [BounceCount]   TINYINT            DEFAULT ((0)) NOT NULL,
    [FailureReason] NVARCHAR (500)     NULL,
    [AttemptCount]  TINYINT            DEFAULT ((0)) NOT NULL,
    PRIMARY KEY CLUSTERED ([LogID] ASC),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

