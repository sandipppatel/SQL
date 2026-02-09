CREATE TABLE [dbo].[APIResponseLogTxn] (
    [APIResponseLogTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ResponseCode]        VARCHAR (250)    NULL,
    [ResponseResult]      VARCHAR (MAX)    NULL,
    [CandidateID]         INT              NULL,
    [RequestSentOn]       DATETIME         NOT NULL,
    [RequestReceivedOn]   DATETIME         NOT NULL,
    [Usage]               VARCHAR (250)    NULL,
    [CreatedBy]           INT              NOT NULL,
    [CreatedDate]         DATETIME         NOT NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

