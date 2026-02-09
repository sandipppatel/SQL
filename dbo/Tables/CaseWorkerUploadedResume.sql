CREATE TABLE [dbo].[CaseWorkerUploadedResume] (
    [CaseWorkerUploadedResumeID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]                     INT              NOT NULL,
    [DocumentName]               VARCHAR (300)    NULL,
    [DocumentType]               VARCHAR (255)    NULL,
    [DocumentExtension]          VARCHAR (10)     NULL,
    [DocumentContent]            VARBINARY (MAX)  NULL,
    [DocumentHTMLContent]        VARCHAR (MAX)    NULL,
    [DocumentComments]           VARCHAR (500)    NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_CaseWorkerUploadedResume_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CaseWorkerUploadedResume] PRIMARY KEY CLUSTERED ([CaseWorkerUploadedResumeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

