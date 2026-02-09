CREATE TABLE [dbo].[Erm_MedicaidActivityLogDocument] (
    [ActivityLogDocumentId] INT             IDENTITY (1, 1) NOT NULL,
    [ActivityLogId]         INT             NOT NULL,
    [FileName]              NVARCHAR (500)  NOT NULL,
    [ContentType]           NVARCHAR (500)  NOT NULL,
    [Content]               VARBINARY (MAX) NOT NULL,
    [CreatedBy]             INT             NOT NULL,
    [CreatedDate]           DATETIME        DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]            INT             NOT NULL,
    [ModifiedDate]          DATETIME        NULL,
    PRIMARY KEY CLUSTERED ([ActivityLogDocumentId] ASC),
    FOREIGN KEY ([ActivityLogId]) REFERENCES [dbo].[Erm_MedicaidActivityLog] ([ActivityLogId])
);


GO

