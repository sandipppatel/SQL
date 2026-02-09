CREATE TABLE [dbo].[SubmissionClientDetailTxn] (
    [SubmissionClientDetailTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionID]                INT              NOT NULL,
    [HasWorkedForClient]          BIT              NOT NULL,
    [WorkStartDate]               DATETIME         NULL,
    [WorkEndDate]                 DATETIME         NULL,
    [Department]                  VARCHAR (100)    NULL,
    [Supervisor]                  VARCHAR (100)    NULL,
    [HasWorkedForCategory]        BIT              NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [CreatedDate]                 DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SubmissionClientDetailTxnId] ASC) WITH (FILLFACTOR = 90)
);


GO

