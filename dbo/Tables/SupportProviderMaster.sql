CREATE TABLE [dbo].[SupportProviderMaster] (
    [SupportProviderID]     INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderCode]   VARCHAR (20)     NULL,
    [SupportProviderName]   VARCHAR (100)    NOT NULL,
    [IsActive]              BIT              CONSTRAINT [DF_SupportProviderMaster_IsActive] DEFAULT ((0)) NOT NULL,
    [ServiceOfferID]        INT              NULL,
    [IsVerify]              BIT              NULL,
    [Comments]              VARCHAR (MAX)    NULL,
    [VerifyBy]              INT              NULL,
    [VerifyDate]            DATETIME         NULL,
    [JobTitle]              VARCHAR (100)    NULL,
    [SupportProviderTypeID] TINYINT          NULL,
    [AboutSupportProvider]  VARCHAR (1000)   NULL,
    [RCIUserID]             INT              NULL,
    [CreatedBy]             INT              NULL,
    [CreatedDate]           DATETIME         NULL,
    [ModifiedBy]            INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [ShowEngagements]       BIT              NULL,
    [RegistrationSource]    VARCHAR (50)     NULL,
    [IsVMP]                 BIT              NULL,
    [RestrictVisibility]    BIT              DEFAULT ((0)) NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [CompanyTypeID]         TINYINT          NULL,
    CONSTRAINT [PK_SupportProviderMaster] PRIMARY KEY CLUSTERED ([SupportProviderID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderMaster_CompanyType] FOREIGN KEY ([CompanyTypeID]) REFERENCES [dbo].[CompanyTypeMaster] ([CompanyTypeID]),
    CONSTRAINT [FK_SupportProviderMaster_ServiceOfferMaster] FOREIGN KEY ([ServiceOfferID]) REFERENCES [dbo].[ServiceOfferMaster] ([ServiceOfferID])
);


GO

