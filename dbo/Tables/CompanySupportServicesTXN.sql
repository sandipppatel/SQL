CREATE TABLE [dbo].[CompanySupportServicesTXN] (
    [CompanySupportSvrID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportSvrID]        INT              NOT NULL,
    [CompanyID]           INT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanySupportSvr] PRIMARY KEY CLUSTERED ([CompanySupportSvrID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CompanySupportServicesTXN_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID]),
    CONSTRAINT [FK_CompanySupportServicesTXN_SupportServicesMaster] FOREIGN KEY ([SupportSvrID]) REFERENCES [dbo].[SupportServicesMaster] ([SupportSvrID])
);


GO

