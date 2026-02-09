CREATE TABLE [dbo].[SponsorshipTypeMaster] (
    [SponsorshipTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [SponsoreshipType]  VARCHAR (50)     NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_SponsorshipTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SponsorshipTypeMaster] PRIMARY KEY CLUSTERED ([SponsorshipTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

