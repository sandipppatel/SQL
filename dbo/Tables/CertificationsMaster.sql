CREATE TABLE [dbo].[CertificationsMaster] (
    [CertificationsID]   INT              IDENTITY (1, 1) NOT NULL,
    [CertificationsText] VARCHAR (100)    NOT NULL,
    [CompanyID]          INT              NULL,
    [IsActive]           BIT              CONSTRAINT [DF_CertificationsMaster_IsActive] DEFAULT ((1)) NULL,
    [CreatedDate]        DATETIME         NULL,
    [CreatedBy]          INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [ModifiedBy]         INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CertificationsMaster] PRIMARY KEY CLUSTERED ([CertificationsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

