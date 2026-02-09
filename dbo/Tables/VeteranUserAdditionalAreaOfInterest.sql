CREATE TABLE [dbo].[VeteranUserAdditionalAreaOfInterest] (
    [VeteranUserAdditionalAreaOfInterestID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserAdditionalSkillID]          INT              NOT NULL,
    [AdditionalAreaOfInterest]              VARCHAR (4000)   NULL,
    [LinkID]                                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserAdditionalAreaOfInterest] PRIMARY KEY CLUSTERED ([VeteranUserAdditionalAreaOfInterestID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserAdditionalAreaOfInterest_VeteranUserAdditionalSkill] FOREIGN KEY ([VeteranUserAdditionalSkillID]) REFERENCES [dbo].[VeteranUserAdditionalSkill] ([VeteranUserAdditionalSkillID])
);


GO

