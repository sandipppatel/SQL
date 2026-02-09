CREATE TABLE [dbo].[Replica_FeedbackFileTxn] (
    [FeedbackFileTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [FeedbackID]        INT              NOT NULL,
    [FileName]          VARCHAR (255)    NOT NULL,
    [FileType]          VARCHAR (255)    NOT NULL,
    [FileExtension]     VARCHAR (255)    NOT NULL,
    [FileContent]       VARBINARY (MAX)  NOT NULL,
    [FileUploadedDate]  DATETIME         NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_Replica_FeedbackFileTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Replica_FeedbackFileTxn] PRIMARY KEY CLUSTERED ([FeedbackFileTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_Replica_FeedbackFileTxn_Replica_Feedback] FOREIGN KEY ([FeedbackID]) REFERENCES [dbo].[Replica_Feedback] ([FeedbackID]) ON DELETE CASCADE
);


GO

