CREATE TABLE [dbo].[CompanyServiceProviderMapping] (
    [CompanyServiceProviderMappingID] INT              IDENTITY (1, 1) NOT NULL,
    [ParentCompanyId]                 INT              NOT NULL,
    [CompanyID]                       INT              NOT NULL,
    [IsActive]                        BIT              DEFAULT ((0)) NOT NULL,
    [CreatedBy]                       INT              NOT NULL,
    [CreatedDate]                     DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                      INT              NULL,
    [ModifiedDate]                    DATETIME         NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyServiceProviderMapping] PRIMARY KEY CLUSTERED ([CompanyServiceProviderMappingID] ASC) WITH (FILLFACTOR = 90)
);


GO

