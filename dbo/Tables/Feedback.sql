CREATE TABLE [dbo].[Feedback] (
    [FeedbackID]            INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreateDate]            DATETIME         NOT NULL,
    [Description]           VARCHAR (MAX)    NOT NULL,
    [FeedbackTypeID]        INT              NOT NULL,
    [SeverityTypeID]        INT              NOT NULL,
    [Reason]                VARCHAR (MAX)    NOT NULL,
    [Implicationofnoaction] VARCHAR (MAX)    NOT NULL,
    [FeedbackStatusID]      INT              NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_Feedback_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Feedback] PRIMARY KEY CLUSTERED ([FeedbackID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_Feedback_FeedbackStatus ] FOREIGN KEY ([FeedbackStatusID]) REFERENCES [dbo].[FeedbackStatus] ([FeedbackStatusID]),
    CONSTRAINT [fk_Feedback_FeedbackTypeMaster] FOREIGN KEY ([FeedbackTypeID]) REFERENCES [dbo].[FeedbackTypeMaster] ([FeedbackTypeID]),
    CONSTRAINT [fk_Feedback_SeverityTypeMaster] FOREIGN KEY ([SeverityTypeID]) REFERENCES [dbo].[SeverityTypeMaster] ([SeverityTypeID]),
    CONSTRAINT [FK_Feedback_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

