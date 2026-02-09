CREATE TABLE [dbo].[CommunityMemberMaster] (
    [CommunityMemberID]             INT              IDENTITY (1, 1) NOT NULL,
    [Email]                         VARCHAR (150)    NOT NULL,
    [Password]                      VARCHAR (150)    NULL,
    [CommunityMemberTypeID]         INT              NOT NULL,
    [RegisteredDate]                DATETIME         NULL,
    [JSEmail]                       VARCHAR (150)    NULL,
    [WWID]                          INT              NULL,
    [TenantMasterId]                INT              NULL,
    [WantToAttendInterviewTraining] BIT              NULL,
    [WantToIsAttendIUTraining]      BIT              NULL,
    [IsIUTrainingCompleted]         BIT              NULL,
    [IsInterviewTrainingCompleted]  BIT              NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    [PasswordHashEncoded]           NVARCHAR (MAX)   NULL,
    [Salt]                          VARBINARY (32)   NULL,
    [CompanyID]                     INT              NULL,
    CONSTRAINT [pk_CommunityMemberMaster] PRIMARY KEY CLUSTERED ([CommunityMemberID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberMaster_CommunityMemberTypeMaster] FOREIGN KEY ([CommunityMemberTypeID]) REFERENCES [dbo].[CommunityMemberTypeMaster] ([CommunityMemberTypeID])
);


GO

CREATE FULLTEXT INDEX ON [dbo].[CommunityMemberMaster]
    ([Email] LANGUAGE 1033)
    KEY INDEX [pk_CommunityMemberMaster]
    ON [CommunityCatalog];


GO

