CREATE TABLE [dbo].[VeteranUserMilitaryCertificates] (
    [VeteranUserMilitaryCertificatesID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserMilitaryServiceID]      INT              NOT NULL,
    [CertificateName]                   VARCHAR (150)    NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserMilitaryCertificates] PRIMARY KEY CLUSTERED ([VeteranUserMilitaryCertificatesID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserMilitaryCertificates_VeteranUserMilitaryService] FOREIGN KEY ([VeteranUserMilitaryServiceID]) REFERENCES [dbo].[VeteranUserMilitaryService] ([VeteranUserMilitaryServiceID])
);


GO

