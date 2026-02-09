CREATE TABLE [dbo].[VeteranUserResume] (
    [VeteranUserResumeID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserID]       INT              NOT NULL,
    [DocumentName]        VARCHAR (300)    NOT NULL,
    [DocumentType]        VARCHAR (255)    NOT NULL,
    [DocumentExtension]   VARCHAR (10)     NOT NULL,
    [DocumentContent]     VARBINARY (MAX)  NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserResume] PRIMARY KEY CLUSTERED ([VeteranUserResumeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserResume_VeteranUserMaster] FOREIGN KEY ([VeteranUserID]) REFERENCES [dbo].[VeteranUserMaster] ([VeteranUserID])
);


GO

