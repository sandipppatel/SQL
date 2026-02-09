CREATE TABLE [dbo].[AddressMaster] (
    [AddressID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Address1]  VARCHAR (200)    NULL,
    [Address2]  VARCHAR (200)    NULL,
    [ZIPCodeID] INT              NOT NULL,
    [CompanyID] TINYINT          CONSTRAINT [DF_AddressMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL,
    [CountryID] INT              NULL,
    [CityID]    INT              NULL,
    CONSTRAINT [PK_AddressMaster] PRIMARY KEY CLUSTERED ([AddressID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_AddressMaster_ZIPCodeMaster] FOREIGN KEY ([ZIPCodeID]) REFERENCES [dbo].[ZIPCodeMaster] ([ZIPCodeID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_ZIPCodeID]
    ON [dbo].[AddressMaster]([ZIPCodeID] ASC) WITH (FILLFACTOR = 90);


GO

