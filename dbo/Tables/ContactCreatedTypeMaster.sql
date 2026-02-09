CREATE TABLE [dbo].[ContactCreatedTypeMaster] (
    [ContactCreatedTypeID]   TINYINT          IDENTITY (1, 1) NOT NULL,
    [ContactCretaedTypeName] VARCHAR (50)     NOT NULL,
    [IsActvie]               BIT              CONSTRAINT [DF_ContactCreatedTypeMaster_IsActvie] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContactCreatedTypeMaster] PRIMARY KEY CLUSTERED ([ContactCreatedTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

