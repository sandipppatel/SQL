CREATE TABLE [dbo].[VeteranUserMilitaryDD214Form] (
    [VeteranUserMilitaryDD214FormID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserMilitaryServiceID]   INT              NOT NULL,
    [DocumentName]                   VARCHAR (300)    NULL,
    [DocumentType]                   VARCHAR (255)    NULL,
    [DocumentExtension]              VARCHAR (10)     NULL,
    [DocumentContent]                VARBINARY (MAX)  NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserMilitaryDD214Form] PRIMARY KEY CLUSTERED ([VeteranUserMilitaryDD214FormID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserMilitaryDD214Form_VeteranUserMilitaryService] FOREIGN KEY ([VeteranUserMilitaryServiceID]) REFERENCES [dbo].[VeteranUserMilitaryService] ([VeteranUserMilitaryServiceID])
);


GO

