CREATE TABLE [dbo].[SponsorshipEmploymentStatus] (
    [SponsorshipEmploymentStatusID] INT              IDENTITY (1, 1) NOT NULL,
    [SponsoreshipStatus]            VARCHAR (50)     NOT NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_SponsorshipEmploymentStatus_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SponsorshipEmploymentStatus] PRIMARY KEY CLUSTERED ([SponsorshipEmploymentStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

