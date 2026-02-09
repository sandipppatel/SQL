CREATE TABLE [dbo].[EmploymentOfferAcceptedTXN] (
    [EmploymentOATXNID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentMasterID] INT              NOT NULL,
    [OfferAcceptedTXNID] INT              NOT NULL,
    [IsEmployee]         BIT              DEFAULT ((1)) NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_EmploymentOfferAcceptedTXN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentOfferAcceptedTXN] PRIMARY KEY CLUSTERED ([EmploymentOATXNID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentOfferAcceptedTXN_EmploymentMaster] FOREIGN KEY ([EmploymentMasterID]) REFERENCES [dbo].[EmploymentMaster] ([EmploymentMasterID]),
    CONSTRAINT [FK_EmploymentOfferAcceptedTXN_OfferAcceptedTXN] FOREIGN KEY ([OfferAcceptedTXNID]) REFERENCES [dbo].[OfferAcceptedTXN] ([OfferAcceptedTXNID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CompanyID_EmploymentOATXNID]
    ON [dbo].[EmploymentOfferAcceptedTXN]([CompanyID] ASC, [EmploymentOATXNID] ASC)
    INCLUDE([EmploymentMasterID], [OfferAcceptedTXNID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_EmploymentOfferAcceptedTXN_OfferAcceptedTXNID]
    ON [dbo].[EmploymentOfferAcceptedTXN]([OfferAcceptedTXNID] DESC)
    INCLUDE([EmploymentOATXNID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

