CREATE TABLE [dbo].[VeteranUserEducationPresentStudying] (
    [VeteranUserEducationPresentStudyingID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserEducationID]                INT              NOT NULL,
    [PresentSchoolName]                     VARCHAR (150)    NULL,
    [PresentCourseWork]                     VARCHAR (250)    NULL,
    [DoPlanforGraduateID]                   INT              CONSTRAINT [DF_VeteranUserEducationPresentStudying_DoPlanforGraduate] DEFAULT ((0)) NULL,
    [WhenPlanforGraduate]                   VARCHAR (20)     NULL,
    [LinkID]                                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserEducationPresentStudying] PRIMARY KEY CLUSTERED ([VeteranUserEducationPresentStudyingID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserEducationPresentStudying_VeteranUserEducation] FOREIGN KEY ([VeteranUserEducationID]) REFERENCES [dbo].[VeteranUserEducation] ([VeteranUserEducationID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-yes, 2- no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserEducationPresentStudying', @level2type = N'COLUMN', @level2name = N'DoPlanforGraduateID';


GO

