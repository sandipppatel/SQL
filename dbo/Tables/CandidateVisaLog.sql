CREATE TABLE [dbo].[CandidateVisaLog] (
    [CandidateVisaLogID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VisaID]             INT              NULL,
    [VisaExpiryDate]     DATETIME         NULL,
    [CandidateID]        INT              NULL,
    [VisaNote]           VARCHAR (500)    NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_CandidateVisaLog_CompanyMaster] DEFAULT ((1)) NULL,
    [UserID]             INT              NULL,
    [CreatedDate]        DATETIME         DEFAULT (getdate()) NOT NULL,
    [FromPage]           VARCHAR (20)     NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateVisaLog] PRIMARY KEY CLUSTERED ([CandidateVisaLogID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

