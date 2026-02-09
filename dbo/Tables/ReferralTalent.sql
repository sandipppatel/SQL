CREATE TABLE [dbo].[ReferralTalent] (
    [ReferralTalentId]  INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]    INT              NOT NULL,
    [EmployeeFirstname] NVARCHAR (64)    NOT NULL,
    [EmployeeLastname]  NVARCHAR (64)    NOT NULL,
    [EmployeeEmail]     NVARCHAR (128)   NOT NULL,
    [EmployeePhone]     NVARCHAR (15)    NOT NULL,
    [TalentFirstname]   NVARCHAR (64)    NOT NULL,
    [TalentLastname]    NVARCHAR (64)    NOT NULL,
    [TalentEmail]       NVARCHAR (128)   NOT NULL,
    [TalentPhone]       NVARCHAR (15)    NOT NULL,
    [TalentCountryId]   INT              NOT NULL,
    [TalentZipcode]     NVARCHAR (12)    NOT NULL,
    [TalentInterest]    NVARCHAR (512)   NULL,
    [IsContact]         BIT              CONSTRAINT [DF_ReferralTalent_IsContact] DEFAULT ((0)) NOT NULL,
    [IsSubscribe]       BIT              CONSTRAINT [DF_ReferralTalent_IsSubscribe] DEFAULT ((0)) NOT NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [UpdatedDate]       DATETIME         NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReferralTalent] PRIMARY KEY CLUSTERED ([ReferralTalentId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ReferralTalent_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

