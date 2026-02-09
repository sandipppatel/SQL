CREATE TABLE [dbo].[EmploymentSponsorship] (
    [EmploymentSponsorshipID]       INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID]             INT              NOT NULL,
    [StartDate]                     DATETIME         NOT NULL,
    [EndDate]                       DATETIME         NULL,
    [Rate]                          NUMERIC (8, 2)   NULL,
    [SponsorshipEmploymentStatusID] INT              NOT NULL,
    [StatusExpiryDate]              DATETIME         NULL,
    [SponsorshipTypeID]             INT              NOT NULL,
    [IsApproved]                    BIT              CONSTRAINT [DF_EmploymentSponsorship_IsApproved] DEFAULT ((0)) NOT NULL,
    [CreatedBy]                     INT              NOT NULL,
    [CreatedDate]                   DATETIME         CONSTRAINT [DF_EmploymentSponsorship_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_EmploymentSponsorship_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentSponsorship] PRIMARY KEY CLUSTERED ([EmploymentSponsorshipID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmploymentSponsorship_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID]),
    CONSTRAINT [fk_EmploymentSponsorship_SponsorshipEmploymentStatus] FOREIGN KEY ([SponsorshipEmploymentStatusID]) REFERENCES [dbo].[SponsorshipEmploymentStatus] ([SponsorshipEmploymentStatusID]),
    CONSTRAINT [fk_EmploymentSponsorship_SponsorshipTypeMaster] FOREIGN KEY ([SponsorshipTypeID]) REFERENCES [dbo].[SponsorshipTypeMaster] ([SponsorshipTypeID])
);


GO

