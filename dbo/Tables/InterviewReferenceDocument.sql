CREATE TABLE [dbo].[InterviewReferenceDocument] (
    [RefDocumentID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InterviewID]     INT              NOT NULL,
    [RefDocumentFile] VARBINARY (MAX)  NOT NULL,
    [RefDocumentName] VARCHAR (300)    NOT NULL,
    [RefDocumentType] VARCHAR (255)    NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_InterviewReferenceDocument_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewReferenceDocument] PRIMARY KEY CLUSTERED ([RefDocumentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_IInterviewReferenceDocument_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID])
);


GO

