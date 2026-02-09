CREATE TABLE [dbo].[TenantPasscode] (
    [TenantPasscodeId] INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]   INT              NOT NULL,
    [FirstName]        VARCHAR (250)    NOT NULL,
    [LastName]         VARCHAR (250)    NOT NULL,
    [Email]            VARCHAR (250)    NOT NULL,
    [Passcode]         VARCHAR (6)      NOT NULL,
    [PasscodeDate]     DATETIME         NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantPasscode] PRIMARY KEY CLUSTERED ([TenantPasscodeId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_TenantPasscode_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

