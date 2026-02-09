CREATE TABLE [dbo].[Replica_Feedback] (
    [FeedbackID]            INT              IDENTITY (1, 1) NOT NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreateDate]            DATETIME         NOT NULL,
    [Description]           VARCHAR (MAX)    NOT NULL,
    [FeedbackTypeID]        INT              NOT NULL,
    [SeverityTypeID]        INT              NOT NULL,
    [Reason]                VARCHAR (MAX)    NOT NULL,
    [Implicationofnoaction] VARCHAR (MAX)    NOT NULL,
    [FeedbackStatusID]      INT              NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_Replica_Feedback_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Replica_Feedback] PRIMARY KEY CLUSTERED ([FeedbackID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

