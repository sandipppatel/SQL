CREATE TABLE [dbo].[ApplicationUpdate] (
    [AppUpdateId]   INT              IDENTITY (1, 1) NOT NULL,
    [ProductId]     INT              NOT NULL,
    [app_version]   VARCHAR (50)     NOT NULL,
    [version_code]  VARCHAR (50)     NOT NULL,
    [IsMajorUpdate] BIT              CONSTRAINT [DF_ApplicationUpdate_IsMajorUpdate] DEFAULT ((1)) NOT NULL,
    [CreatedDate]   DATETIME         CONSTRAINT [DF_ApplicationUpdate_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]  DATETIME         NULL,
    [UpdateDetail]  VARCHAR (4000)   NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_ApplicationUpdate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ApplicationUpdate] PRIMARY KEY CLUSTERED ([AppUpdateId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1 = Android and 2 = iOS', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'ApplicationUpdate', @level2type = N'COLUMN', @level2name = N'ProductId';


GO

