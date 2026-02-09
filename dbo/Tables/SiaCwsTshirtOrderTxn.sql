CREATE TABLE [dbo].[SiaCwsTshirtOrderTxn] (
    [SiacwsTshirtOrderTxnID]    INT              IDENTITY (1, 1) NOT NULL,
    [SiacwsTshirtOrderMasterID] INT              NOT NULL,
    [Name]                      VARCHAR (250)    NOT NULL,
    [Email]                     VARCHAR (255)    NOT NULL,
    [Phone]                     VARCHAR (15)     NULL,
    [Size]                      VARCHAR (5)      NOT NULL,
    [Address]                   VARCHAR (200)    NULL,
    [ZIPCode]                   NVARCHAR (30)    NULL,
    [Organization]              VARCHAR (150)    NULL,
    [Color]                     VARCHAR (10)     NULL,
    [CityName]                  VARCHAR (100)    NULL,
    [StateName]                 VARCHAR (100)    NULL,
    [ComplimentaryGiftOptions]  VARCHAR (100)    NULL,
    [FirstName]                 VARCHAR (250)    NULL,
    [LastName]                  VARCHAR (250)    NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SiaCwsTshirtOrderTxn] PRIMARY KEY CLUSTERED ([SiacwsTshirtOrderTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SiaCwsTshirtOrderTxn_SiaCwsTshirtOrderMaster] FOREIGN KEY ([SiacwsTshirtOrderMasterID]) REFERENCES [dbo].[SiaCwsTshirtOrderMaster] ([SiacwsTshirtOrderMasterID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_SiacwsTshirtOrderMasterID]
    ON [dbo].[SiaCwsTshirtOrderTxn]([SiacwsTshirtOrderMasterID] ASC)
    INCLUDE([Name], [Email], [Phone], [Size], [Address], [ZIPCode], [Organization], [Color], [CityName], [StateName], [ComplimentaryGiftOptions], [FirstName], [LastName]) WITH (FILLFACTOR = 90);


GO

