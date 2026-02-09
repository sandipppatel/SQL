CREATE TABLE [dbo].[UserClientChecks] (
    [UserClientCheckID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientCheckID]     INT              NOT NULL,
    [OfferAcceptedID]   INT              NOT NULL,
    [IsChecked]         BIT              CONSTRAINT [DF_UserClientChecks_IsChecked] DEFAULT ((0)) NOT NULL,
    [UserComment]       VARCHAR (MAX)    NULL,
    [CreatedBy]         INT              NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [ClientDivisionID]  INT              NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_UserClientChecks_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserClientChecks] PRIMARY KEY CLUSTERED ([UserClientCheckID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserClientChecks_ClientChecks] FOREIGN KEY ([ClientCheckID]) REFERENCES [dbo].[ClientChecks] ([ClientCheckID]),
    CONSTRAINT [FK_UserClientChecks_ClientDivision] FOREIGN KEY ([ClientDivisionID]) REFERENCES [dbo].[ClientDivision] ([ClientDivisionID]),
    CONSTRAINT [FK_UserClientChecks_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

