CREATE TABLE [dbo].[TenantSiteSetting] (
    [TenantSiteSettingId]      INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]           INT              NOT NULL,
    [EnablePasscode]           BIT              CONSTRAINT [DF_TenantSiteSetting_EnablePasscode] DEFAULT ((0)) NOT NULL,
    [PasscodeText]             NVARCHAR (128)   NULL,
    [IsCaseSensitive]          BIT              CONSTRAINT [DF_TenantSiteSetting_IsCaseSensitive] DEFAULT ((0)) NOT NULL,
    [RequestEmailsForPasscode] NVARCHAR (MAX)   NULL,
    [EnableInstructionPanel]   BIT              CONSTRAINT [DF_TenantSiteSetting_EnableInstructionPanel] DEFAULT ((0)) NOT NULL,
    [InstructionPanelText]     NVARCHAR (MAX)   NULL,
    [JoinTheMovement]          NVARCHAR (MAX)   NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantSiteSetting] PRIMARY KEY CLUSTERED ([TenantSiteSettingId] ASC) WITH (FILLFACTOR = 90)
);


GO

