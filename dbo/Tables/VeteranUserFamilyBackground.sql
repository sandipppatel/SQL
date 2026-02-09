CREATE TABLE [dbo].[VeteranUserFamilyBackground] (
    [VeteranUserFamilyBackgroundID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]                          INT              NOT NULL,
    [MarriageStatusTypeID]            INT              NULL,
    [HaveAnyChildrenID]               INT              NULL,
    [FamilyMemberSeekingEmploymentID] INT              NULL,
    [NeedAnyFamilySupportID]          INT              NULL,
    [NeedAnyFinancialSupportID]       INT              NULL,
    [FamilyMemberHavingSpecialNeedID] INT              NULL,
    [InterestedDIYbyViaQuestID]       INT              NULL,
    [CreatedBy]                       INT              NULL,
    [CreatedDate]                     DATETIME         CONSTRAINT [DF_VeteranUserFamilyBackground_CreatedDate] DEFAULT (getdate()) NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserFamilyBackground] PRIMARY KEY CLUSTERED ([VeteranUserFamilyBackgroundID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserFamilyBackground_MarriageStatusTypeMaster] FOREIGN KEY ([MarriageStatusTypeID]) REFERENCES [dbo].[MarriageStatusTypeMaster] ([MarriageStatusTypeID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1- yes ,2-no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserFamilyBackground', @level2type = N'COLUMN', @level2name = N'FamilyMemberSeekingEmploymentID';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1- yes ,2-no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserFamilyBackground', @level2type = N'COLUMN', @level2name = N'HaveAnyChildrenID';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1- yes ,2-no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserFamilyBackground', @level2type = N'COLUMN', @level2name = N'InterestedDIYbyViaQuestID';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1- yes ,2-no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserFamilyBackground', @level2type = N'COLUMN', @level2name = N'FamilyMemberHavingSpecialNeedID';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1- yes ,2-no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserFamilyBackground', @level2type = N'COLUMN', @level2name = N'NeedAnyFinancialSupportID';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1- yes ,2-no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserFamilyBackground', @level2type = N'COLUMN', @level2name = N'NeedAnyFamilySupportID';


GO

