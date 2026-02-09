CREATE TABLE [dbo].[CommunityRegistrationRequest] (
    [CommunityRegistrationRequestID] INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]                      VARCHAR (50)     NULL,
    [LastName]                       VARCHAR (50)     NULL,
    [PersonalEmail]                  VARCHAR (255)    NULL,
    [MobileNumber]                   VARCHAR (15)     NULL,
    [Password]                       VARCHAR (100)    NULL,
    [CommunityName]                  VARCHAR (100)    NULL,
    [EmailDomain]                    VARCHAR (100)    NULL,
    [OrganizationName]               VARCHAR (100)    NULL,
    [OrganizationURL]                VARCHAR (255)    NULL,
    [CommunityAdminEmail]            VARCHAR (255)    NULL,
    [HiringManagerName]              VARCHAR (100)    NULL,
    [HiringManagerEmail]             VARCHAR (255)    NULL,
    [Slogan]                         VARCHAR (100)    NULL,
    [CommunityID]                    INT              NULL,
    [UserTypeID]                     TINYINT          NULL,
    [IsPrivate]                      BIT              CONSTRAINT [DF__Community__IsPri__65C9084D] DEFAULT ((0)) NOT NULL,
    [ClientTypeID]                   INT              NULL,
    [Logo]                           VARBINARY (MAX)  NULL,
    [IsJoinOtherCommunityRequest]    BIT              CONSTRAINT [DF__Community__IsJoi__4309DBF5] DEFAULT ((0)) NOT NULL,
    [CommunityIDToJoin]              INT              NULL,
    [CreatedDate]                    DATETIME         CONSTRAINT [DF__Community__Creat__4D876A68] DEFAULT (getdate()) NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    [PasswordHashEncoded]            NVARCHAR (2048)  NULL,
    [Salt]                           VARBINARY (32)   NULL,
    [RegistrationSource]             VARCHAR (50)     NULL,
    CONSTRAINT [PK_CommunityRegistrationRequest] PRIMARY KEY CLUSTERED ([CommunityRegistrationRequestID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

