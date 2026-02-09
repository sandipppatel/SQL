CREATE TABLE [dbo].[RegisterCodeCompanyMap] (
    [RegisterCodeCompanyMapId] INT              IDENTITY (1, 1) NOT NULL,
    [RegisterCodeId]           INT              NOT NULL,
    [CompanyID]                INT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserRegisterCodeMap] PRIMARY KEY CLUSTERED ([RegisterCodeCompanyMapId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserRegisterCodeMap_UserMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID])
);


GO

