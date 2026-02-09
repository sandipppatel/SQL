CREATE TABLE [dbo].[VeteranUserEducationSpecialty] (
    [VeteranUserEducationSpecialtyID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserEducationID]          INT              NOT NULL,
    [SpecialtyName]                   VARCHAR (150)    NULL,
    [HonorReceivedDetail]             VARCHAR (250)    NULL,
    [ExtracurricularActivities]       VARCHAR (500)    NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserEducationSpecialty] PRIMARY KEY CLUSTERED ([VeteranUserEducationSpecialtyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserEducationSpecialty_VeteranUserEducation] FOREIGN KEY ([VeteranUserEducationID]) REFERENCES [dbo].[VeteranUserEducation] ([VeteranUserEducationID])
);


GO

