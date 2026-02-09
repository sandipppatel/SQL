CREATE TABLE [dbo].[CandidateJobAlert] (
    [CandidateJobAlertID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]         INT              NULL,
    [AlertName]           VARCHAR (250)    NOT NULL,
    [Email]               VARCHAR (255)    NOT NULL,
    [Keyword]             VARCHAR (1000)   NULL,
    [RemoteOptionTypeID]  INT              NULL,
    [CategoryID]          INT              NULL,
    [ClientID]            INT              NULL,
    [JobTypeID]           INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateJobAlert] PRIMARY KEY CLUSTERED ([CandidateJobAlertID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

