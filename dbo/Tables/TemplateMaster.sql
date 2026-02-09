CREATE TABLE [dbo].[TemplateMaster] (
    [TemplateID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [TemplateTitle]       VARCHAR (100)    NOT NULL,
    [TemplateFile]        VARCHAR (MAX)    NOT NULL,
    [IsTemplateActive]    BIT              NOT NULL,
    [TemplateTypeID]      INT              NOT NULL,
    [ClientAccountTypeID] INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_TemplateMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TemplateMaster] PRIMARY KEY CLUSTERED ([TemplateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_TemplateMaster_ClientAccountType] FOREIGN KEY ([ClientAccountTypeID]) REFERENCES [dbo].[ClientAccountType] ([ClientAccountTypeID]),
    CONSTRAINT [FK_TemplateMaster_TemplateTypeMaster] FOREIGN KEY ([TemplateTypeID]) REFERENCES [dbo].[TemplateTypeMaster] ([TemplateTypeID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_IsTemplateActive_TemplateTypeID_CompanyID]
    ON [dbo].[TemplateMaster]([IsTemplateActive] ASC, [TemplateTypeID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90);


GO

