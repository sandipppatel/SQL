CREATE TABLE [dbo].[LAIOrganizationTxn] (
    [OrganizationName]      VARCHAR (1000)   NULL,
    [CityID]                INT              NOT NULL,
    [StateID]               INT              NOT NULL,
    [TotalCount]            INT              NULL,
    [Type]                  VARCHAR (100)    NULL,
    [LAIOrganizationTypeID] INT              NULL,
    [CreatedDate]           DATETIME         NULL,
    [CreatedBy]             INT              NULL,
    [IsActive]              BIT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [ModifiedBy]            INT              NULL,
    [Remarks]               VARCHAR (1000)   NULL,
    [CountryID]             INT              CONSTRAINT [DF_LAIOrganizationTxn_CountryID] DEFAULT ((1)) NULL,
    [LAIOrganizationTxnID]  INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([LAIOrganizationTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

CREATE NONCLUSTERED INDEX [Ix_LAIOrganizationTypeID_StateID]
    ON [dbo].[LAIOrganizationTxn]([LAIOrganizationTypeID] ASC, [StateID] ASC)
    INCLUDE([CityID]) WITH (FILLFACTOR = 90);


GO

