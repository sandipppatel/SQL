CREATE TABLE [dbo].[RequestTypeControl] (
    [RequestTypeControlID]                         INT              IDENTITY (1, 1) NOT NULL,
    [RequestMasterListID]                          INT              NULL,
    [OnboardingCheckListAddFieldOptionID]          INT              NOT NULL,
    [OnboardingCheckListID]                        INT              NOT NULL,
    [Label]                                        NVARCHAR (MAX)   NOT NULL,
    [Type]                                         VARCHAR (50)     NULL,
    [IsRequired]                                   BIT              NOT NULL,
    [DefaultValue]                                 NVARCHAR (100)   NULL,
    [DataKey]                                      NVARCHAR (100)   NULL,
    [IsActive]                                     BIT              CONSTRAINT [DF_RequestTypeControl_IsActive] DEFAULT ((0)) NOT NULL,
    [ControlValidationRuleID]                      INT              NULL,
    [CreatedBy]                                    INT              NOT NULL,
    [CreatedOn]                                    DATETIME         NOT NULL,
    [UpdatedBy]                                    INT              NULL,
    [UpdatedOn]                                    DATETIME         NULL,
    [Tooltip]                                      NVARCHAR (MAX)   NULL,
    [MinLength]                                    INT              NULL,
    [MaxLength]                                    INT              NULL,
    [SortOrder]                                    INT              NULL,
    [CompanyID]                                    TINYINT          NOT NULL,
    [OnboardingCommonChecklistHeadingNameMasterID] INT              NULL,
    [LinkID]                                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequestTypeControl] PRIMARY KEY CLUSTERED ([RequestTypeControlID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequestTypeControl_ControlValidationRuleMaster] FOREIGN KEY ([ControlValidationRuleID]) REFERENCES [dbo].[ControlValidationRuleMaster] ([ControlValidationRuleMasterID]),
    CONSTRAINT [FK_RequestTypeControl_OnboardingCheckListFieldOptions] FOREIGN KEY ([OnboardingCheckListAddFieldOptionID]) REFERENCES [dbo].[OnboardingCheckListFieldOptions] ([OnboardingCheckListAddFieldOptionID]),
    CONSTRAINT [FK_RequestTypeControl_OnboardingCheckListMaster] FOREIGN KEY ([OnboardingCheckListID]) REFERENCES [dbo].[OnboardingCheckListMaster] ([OnboardingCheckListMasterID]),
    CONSTRAINT [FK_RequestTypeControl_OnboardingRequestMaster] FOREIGN KEY ([RequestMasterListID]) REFERENCES [dbo].[OnboardingRequestMaster] ([OnboardingRequestMasterID])
);


GO

