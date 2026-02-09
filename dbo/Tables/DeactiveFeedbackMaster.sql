CREATE TABLE [dbo].[DeactiveFeedbackMaster] (
    [DeactiveFeedbackID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]             INT              NULL,
    [CandidateID]        INT              NULL,
    [Description]        VARCHAR (500)    NOT NULL,
    [CreatedDate]        DATETIME         NOT NULL,
    [UserTypeID]         TINYINT          NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DeactiveFeedbackMaster] PRIMARY KEY CLUSTERED ([DeactiveFeedbackID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_DeactiveFeedbackMaster_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_DeactiveFeedbackMaster_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_DeactiveFeedbackMaster_UserTypeMaster] FOREIGN KEY ([UserTypeID]) REFERENCES [dbo].[UserTypeMaster] ([UserTypeID])
);


GO

