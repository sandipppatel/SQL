CREATE TABLE [dbo].[CommunityMemberRegistration] (
    [CommunityMemberRegistrationID] INT              IDENTITY (1, 1) NOT NULL,
    [Email]                         VARCHAR (150)    NOT NULL,
    [CommunityClientID]             INT              NULL,
    [VerificationCode]              VARCHAR (500)    NULL,
    [ExpiryDatetime]                DATETIME         CONSTRAINT [DF_CommunityMemberRegistration_ExpiryDatetime] DEFAULT (dateadd(minute,(15),getdate())) NOT NULL,
    [VerificationDatetime]          DATETIME         NULL,
    [IsVerify]                      BIT              CONSTRAINT [DF_CommunityMemberRegistration_IsVerify] DEFAULT ((0)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [pk_CommunityMemberRegistration] PRIMARY KEY CLUSTERED ([CommunityMemberRegistrationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberRegistration_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID])
);


GO

