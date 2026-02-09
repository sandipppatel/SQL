CREATE TABLE [dbo].[CandidateBulkUploadRequestTxn] (
    [CandidateBulkUploadRequestTxnID]    INT              IDENTITY (1, 1) NOT NULL,
    [CandidateBulkUploadRequestMasterID] INT              NOT NULL,
    [FileName]                           VARCHAR (500)    NOT NULL,
    [Comment]                            VARCHAR (1000)   NULL,
    [CandidateID]                        INT              NULL,
    [CreatedDate]                        DATETIME         CONSTRAINT [DF__Candidate__Creat__4543C6CD] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]                       DATETIME         NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__Candidat__FE55ADBF8FA8C15E] PRIMARY KEY CLUSTERED ([CandidateBulkUploadRequestTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

