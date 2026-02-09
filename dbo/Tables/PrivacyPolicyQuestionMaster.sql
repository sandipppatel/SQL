CREATE TABLE [dbo].[PrivacyPolicyQuestionMaster] (
    [PrivacyPolicyQuestionMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [QustionDescription]            VARCHAR (500)    NOT NULL,
    [IsActive]                      BIT              CONSTRAINT [DF_PrivacyPolicyQuestionMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PrivacyPolicyQuestionMaster] PRIMARY KEY CLUSTERED ([PrivacyPolicyQuestionMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

