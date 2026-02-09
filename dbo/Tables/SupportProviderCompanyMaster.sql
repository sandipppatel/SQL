CREATE TABLE [dbo].[SupportProviderCompanyMaster] (
    [CompanyID]          INT              IDENTITY (1, 1) NOT NULL,
    [CompanyCode]        VARCHAR (20)     NULL,
    [CompanyName]        VARCHAR (100)    NOT NULL,
    [IsActive]           BIT              CONSTRAINT [DF_SPCompanyMaster_IsActive] DEFAULT ((0)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    [ServiceOfferID]     INT              NULL,
    [IsVerify]           BIT              NULL,
    [Comments]           VARCHAR (MAX)    NULL,
    [VerifyBy]           INT              NULL,
    [VerifyDate]         DATETIME         NULL,
    [JobTitle]           VARCHAR (100)    NULL,
    [CompanyTypeID]      TINYINT          NULL,
    [AboutCompany]       VARCHAR (1000)   NULL,
    [RCIUserID]          INT              NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF__SPCompanyMaster__Creat__6BFADBA2] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [ShowEngagements]    BIT              CONSTRAINT [DF__SPCompanyMaster__ShowE__3E38D4FC] DEFAULT ((0)) NULL,
    [RegistrationSource] VARCHAR (50)     NULL,
    [IsVMP]              BIT              NULL,
    [RestrictVisibility] BIT              CONSTRAINT [DF__SPCompanyMaster__Restr__38996686] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_SupportProviderCompanyMaster] PRIMARY KEY CLUSTERED ([CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SPCompanyMaster_CompanyTypeMaster] FOREIGN KEY ([CompanyTypeID]) REFERENCES [dbo].[CompanyTypeMaster] ([CompanyTypeID]),
    CONSTRAINT [FK_SPCompanyMaster_ServiceOfferMaster] FOREIGN KEY ([ServiceOfferID]) REFERENCES [dbo].[ServiceOfferMaster] ([ServiceOfferID])
);


GO

