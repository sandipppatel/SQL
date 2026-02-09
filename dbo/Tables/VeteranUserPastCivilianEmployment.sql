CREATE TABLE [dbo].[VeteranUserPastCivilianEmployment] (
    [VeteranUserPastCivilianEmploymentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]                              INT              NOT NULL,
    [HadAnyCivilianEmploymentID]          INT              NOT NULL,
    [SecurityClearanceID]                 INT              NULL,
    [CreatedBy]                           INT              NULL,
    [CreatedDate]                         DATETIME         CONSTRAINT [DF_VeteranUserPastCivilianEmployment_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserPastCivilianEmployment] PRIMARY KEY CLUSTERED ([VeteranUserPastCivilianEmploymentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-yes,2-no,3-Interim Only', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserPastCivilianEmployment', @level2type = N'COLUMN', @level2name = N'SecurityClearanceID';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-yes, 2 -no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserPastCivilianEmployment', @level2type = N'COLUMN', @level2name = N'HadAnyCivilianEmploymentID';


GO

