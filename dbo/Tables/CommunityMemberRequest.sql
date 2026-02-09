CREATE TABLE [dbo].[CommunityMemberRequest] (
    [CommunityMemberRequestID]      INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberRegistrationID] INT              NOT NULL,
    [IsApproved]                    BIT              NULL,
    [Description]                   VARCHAR (1000)   NULL,
    [FirstName]                     VARCHAR (100)    NULL,
    [LastName]                      VARCHAR (100)    NULL,
    [MobileNumber]                  VARCHAR (15)     NULL,
    [Password]                      VARCHAR (150)    NULL,
    [CreatedDate]                   DATETIME         CONSTRAINT [DF_CommunityMemberRequest_CreatedDate] DEFAULT (getdate()) NULL,
    [ModifiedDate]                  DATETIME         CONSTRAINT [DF_CommunityMemberRequest_ModifiedDate] DEFAULT (getdate()) NULL,
    [ReviewedBy]                    INT              NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberRequest] PRIMARY KEY CLUSTERED ([CommunityMemberRequestID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityMemberRequest_CommunityMemberRegistration] FOREIGN KEY ([CommunityMemberRegistrationID]) REFERENCES [dbo].[CommunityMemberRegistration] ([CommunityMemberRegistrationID])
);


GO

