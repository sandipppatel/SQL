CREATE TABLE [dbo].[ClientHolding] (
    [ClientHoldingID]              INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]                     INT              NOT NULL,
    [ResourceCoordinatorID]        INT              NULL,
    [AccountManagerID]             INT              NULL,
    [TeamLeadID]                   INT              NULL,
    [BusinessDevelopmentManagerID] INT              NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_ClientHolding_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [RangamCareID]                 INT              NULL,
    [SDMID]                        INT              NULL,
    [OnboardingExecutiveID]        INT              NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientHolding] PRIMARY KEY CLUSTERED ([ClientHoldingID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientHolding_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientHolding_RangamCareID] FOREIGN KEY ([RangamCareID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_ClientHolding_UserMaster] FOREIGN KEY ([ResourceCoordinatorID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_ClientHolding_UserMaster1] FOREIGN KEY ([AccountManagerID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_ClientHolding_UserMaster2] FOREIGN KEY ([TeamLeadID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_ClientHolding_UserMaster3] FOREIGN KEY ([BusinessDevelopmentManagerID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

