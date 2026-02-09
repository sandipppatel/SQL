CREATE TABLE [dbo].[ClientPartnerEmail] (
    [ClientPartnerEmailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientPartnerID]      INT              NOT NULL,
    [RequirementID]        INT              NOT NULL,
    [IsMailSent]           BIT              CONSTRAINT [DF_ClientPartnerEmail_IsMailSent] DEFAULT ((0)) NOT NULL,
    [CreatedDate]          DATETIME         DEFAULT (getdate()) NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_ClientPartnerEmail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientPartnerEmail] PRIMARY KEY CLUSTERED ([ClientPartnerEmailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientPartnerEmail_ClientPartner] FOREIGN KEY ([ClientPartnerID]) REFERENCES [dbo].[ClientPartner] ([ClientPartnerID]),
    CONSTRAINT [FK_ClientPartnerEmail_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID]
    ON [dbo].[ClientPartnerEmail]([RequirementID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [<Name of Missing Index, sysname,>]
    ON [dbo].[ClientPartnerEmail]([IsMailSent] ASC)
    INCLUDE([ClientPartnerEmailID]) WITH (FILLFACTOR = 85);


GO

