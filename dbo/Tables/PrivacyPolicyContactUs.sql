CREATE TABLE [dbo].[PrivacyPolicyContactUs] (
    [PrivacyPolicyContactUsID]      INT              IDENTITY (1, 1) NOT NULL,
    [PrivacyPolicyQuestionMasterID] INT              NOT NULL,
    [Email]                         VARCHAR (255)    NOT NULL,
    [Description]                   VARCHAR (MAX)    NULL,
    [DateCreated]                   DATETIME         CONSTRAINT [DF_PrivacyPolicyContactUs_DateCreated] DEFAULT (getdate()) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PrivacyPolicyContactUs] PRIMARY KEY CLUSTERED ([PrivacyPolicyContactUsID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_PrivacyPolicyContactUs_PrivacyPolicyQuestionMaster] FOREIGN KEY ([PrivacyPolicyQuestionMasterID]) REFERENCES [dbo].[PrivacyPolicyQuestionMaster] ([PrivacyPolicyQuestionMasterID])
);


GO

