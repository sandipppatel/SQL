CREATE TABLE [dbo].[VeteranUserEducationFutureStudy] (
    [VeteranUserEducationFutureStudyID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserEducationID]            INT              NOT NULL,
    [FutureSchoolName]                  VARCHAR (150)    NOT NULL,
    [FutureCourseWork]                  VARCHAR (250)    NULL,
    [ReasonForNeedStudy]                VARCHAR (500)    NULL,
    [HavebeenAcceptedIntoSchoolID]      INT              NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserEducationFutureStudy] PRIMARY KEY CLUSTERED ([VeteranUserEducationFutureStudyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserEducationFutureStudy_VeteranUserEducation] FOREIGN KEY ([VeteranUserEducationID]) REFERENCES [dbo].[VeteranUserEducation] ([VeteranUserEducationID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-yes, 2- no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserEducationFutureStudy', @level2type = N'COLUMN', @level2name = N'HavebeenAcceptedIntoSchoolID';


GO

