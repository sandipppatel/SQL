CREATE TABLE [dbo].[SiaCwsTshirtOrderMaster] (
    [SiacwsTshirtOrderMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [Name]                      VARCHAR (250)    NULL,
    [Email]                     VARCHAR (255)    NULL,
    [Phone]                     VARCHAR (15)     NULL,
    [Size]                      VARCHAR (5)      NULL,
    [Address]                   VARCHAR (200)    NULL,
    [ZIPCode]                   NVARCHAR (30)    NULL,
    [CreatedDate]               DATETIME         CONSTRAINT [DF_SiaCwsTshirtOrderMaster_CreatedDate] DEFAULT (getdate()) NULL,
    [Organization]              VARCHAR (150)    NULL,
    [Color]                     VARCHAR (10)     NULL,
    [IsActive]                  BIT              DEFAULT ((1)) NULL,
    [CityName]                  VARCHAR (100)    NULL,
    [StateName]                 VARCHAR (100)    NULL,
    [MedimasterID]              INT              NULL,
    [ComplimentaryGiftOptions]  VARCHAR (100)    NULL,
    [GuestFirstName]            VARCHAR (250)    NULL,
    [GuestLastName]             VARCHAR (250)    NULL,
    [FirstName]                 VARCHAR (250)    NULL,
    [LastName]                  VARCHAR (250)    NULL,
    [GuestEmail]                VARCHAR (250)    NULL,
    [TenantMasterId]            INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SiaCwsTshirtOrderMaster] PRIMARY KEY CLUSTERED ([SiacwsTshirtOrderMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SiaCwsTshirtOrderMaster_MediaMaster] FOREIGN KEY ([MedimasterID]) REFERENCES [dbo].[MediaMaster] ([MediaMasterID])
);


GO

