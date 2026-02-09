CREATE TABLE [dbo].[SAResource] (
    [SAResourceID] INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]    VARCHAR (100)    NOT NULL,
    [Email]        VARCHAR (255)    NOT NULL,
    [TenantId]     INT              NULL,
    [CreatedDate]  DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]    INT              NOT NULL,
    [ModifiedDate] DATETIME         NULL,
    [ModifiedBy]   INT              NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SAResourceID] ASC) WITH (FILLFACTOR = 90)
);


GO

