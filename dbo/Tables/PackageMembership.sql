CREATE TABLE [dbo].[PackageMembership] (
    [PackageMembershipID] INT              IDENTITY (1, 1) NOT NULL,
    [CompanyID]           INT              NOT NULL,
    [ServiceOfferID]      INT              NOT NULL,
    [MembershipStartDate] DATETIME         NOT NULL,
    [MembershipEndDate]   DATETIME         NOT NULL,
    [RenewDate]           DATETIME         CONSTRAINT [DF_PackageMembership_RenewDate] DEFAULT (getdate()) NOT NULL,
    [RenewBy]             INT              NULL,
    [IsActive]            BIT              CONSTRAINT [DF_PackageMembership_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PackageMembership] PRIMARY KEY CLUSTERED ([PackageMembershipID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_PackageMembership_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID])
);


GO

