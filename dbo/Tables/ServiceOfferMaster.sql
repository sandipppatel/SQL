CREATE TABLE [dbo].[ServiceOfferMaster] (
    [ServiceOfferID]   INT              IDENTITY (1, 1) NOT NULL,
    [ServiceOfferName] VARCHAR (50)     NOT NULL,
    [Description]      VARCHAR (1000)   NULL,
    [Price]            DECIMAL (8, 2)   NULL,
    [Duration]         VARCHAR (100)    NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    [IsActive]         BIT              NULL,
    [CreatedBy]        INT              NULL,
    [CreatedDate]      DATETIME         NULL,
    [ModifiedBy]       INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    CONSTRAINT [PK_ServiceOfferMaster] PRIMARY KEY CLUSTERED ([ServiceOfferID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

