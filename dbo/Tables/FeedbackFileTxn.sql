CREATE TABLE [dbo].[FeedbackFileTxn] (
    [FeedbackFileTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FeedbackID]        INT              NOT NULL,
    [FileName]          VARCHAR (255)    NOT NULL,
    [FileType]          VARCHAR (255)    NOT NULL,
    [FileExtension]     VARCHAR (255)    NOT NULL,
    [FileContent]       VARBINARY (MAX)  NOT NULL,
    [FileUploadedDate]  DATETIME         DEFAULT (getdate()) NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_FeedbackFileTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FeedbackFileTxn] PRIMARY KEY CLUSTERED ([FeedbackFileTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_FeedbackFileTxn_feedback] FOREIGN KEY ([FeedbackID]) REFERENCES [dbo].[Feedback] ([FeedbackID])
);


GO

