CREATE TABLE [dbo].[MessageMaster] (
    [MessageID]   INT              IDENTITY (1, 1) NOT NULL,
    [TitleName]   VARCHAR (250)    NOT NULL,
    [MessageText] VARCHAR (500)    NOT NULL,
    [MessageType] CHAR (1)         NOT NULL,
    [Date]        DATETIME         CONSTRAINT [DF_MessageMaster_Date] DEFAULT (getdate()) NOT NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_MessageMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MessageMaster] PRIMARY KEY CLUSTERED ([MessageID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'S-success 
F-fail 
E-error ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'MessageMaster', @level2type = N'COLUMN', @level2name = N'MessageType';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Owner', @value = N'Create By : Sandip Patel.', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'MessageMaster';


GO

