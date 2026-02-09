CREATE TABLE [dbo].[ISOReport] (
    [ISOReportId]               INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Companyid]                 TINYINT          CONSTRAINT [DF_ISOReport_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [FromDate]                  DATETIME         NULL,
    [ToDate]                    DATETIME         NULL,
    [NoofReqs]                  INT              NULL,
    [NoofSubmission]            INT              NULL,
    [NoofInterview]             INT              NULL,
    [NoofHires]                 INT              NULL,
    [RatioReqSubmission]        FLOAT (53)       NULL,
    [RatioSubmissionInterview]  FLOAT (53)       NULL,
    [RatioInterviewhire]        FLOAT (53)       NULL,
    [ResultReqSubmission]       FLOAT (53)       NULL,
    [ResultSubmissionInterview] FLOAT (53)       NULL,
    [ResultInterviewhire]       FLOAT (53)       NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ISOReport] PRIMARY KEY CLUSTERED ([ISOReportId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

