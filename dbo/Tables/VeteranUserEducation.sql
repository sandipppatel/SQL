CREATE TABLE [dbo].[VeteranUserEducation] (
    [VeteranUserEducationID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]                      INT              NOT NULL,
    [CivilianEducationID]         INT              NULL,
    [SchoolName]                  VARCHAR (150)    NULL,
    [SchoolCompletionDate]        VARCHAR (20)     NULL,
    [HaveAnySpecialtyID]          INT              NULL,
    [PresentlyEnrolledAnyClassID] INT              NULL,
    [ApplyFutureStudyID]          INT              NULL,
    [DegreeCertificate]           VARCHAR (150)    NULL,
    [AreaOfInterested]            VARCHAR (1000)   NULL,
    [CreatedBy]                   INT              NULL,
    [CreatedDate]                 DATETIME         CONSTRAINT [DF_VeteranUserEducation_CreatedDate] DEFAULT (getdate()) NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserEducation] PRIMARY KEY CLUSTERED ([VeteranUserEducationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserEducation_CivilianEducationMaster] FOREIGN KEY ([CivilianEducationID]) REFERENCES [dbo].[CivilianEducationMaster] ([CivilianEducationID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-Yes, 2-No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserEducation', @level2type = N'COLUMN', @level2name = N'HaveAnySpecialtyID';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-Yes, 2-No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserEducation', @level2type = N'COLUMN', @level2name = N'ApplyFutureStudyID';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-Yes, 2-No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserEducation', @level2type = N'COLUMN', @level2name = N'PresentlyEnrolledAnyClassID';


GO

