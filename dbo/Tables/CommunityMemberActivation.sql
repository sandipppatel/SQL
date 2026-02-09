CREATE TABLE [dbo].[CommunityMemberActivation] (
    [CommunityMemberActivationID]   INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]             INT              NOT NULL,
    [IsActive]                      BIT              CONSTRAINT [DF_CommunityMemberActivation_IsActive] DEFAULT ((1)) NOT NULL,
    [ActivationDate]                DATETIME         CONSTRAINT [DF_CommunityMemberActivation_ActivationDate] DEFAULT (getdate()) NOT NULL,
    [DeactivationDate]              DATETIME         NULL,
    [CommunityMemberRegistrationID] INT              NULL,
    [ModifiedByCommunityMemberID]   INT              NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [pk_CommunityMemberActivation] PRIMARY KEY CLUSTERED ([CommunityMemberActivationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberActivation_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityMemberActivation_CommunityMemberRegistration] FOREIGN KEY ([CommunityMemberRegistrationID]) REFERENCES [dbo].[CommunityMemberRegistration] ([CommunityMemberRegistrationID])
);


GO

