CREATE TABLE [dbo].[CompanyMaster] (
    [CompanyID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CompanyCode]        VARCHAR (20)     NULL,
    [CompanyName]        VARCHAR (100)    NOT NULL,
    [IsActive]           BIT              CONSTRAINT [DF_CompanyMaster_IsActive] DEFAULT ((0)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    [ServiceOfferID]     INT              NULL,
    [IsVerify]           BIT              DEFAULT ((0)) NULL,
    [Comments]           VARCHAR (MAX)    NULL,
    [VerifyBy]           INT              NULL,
    [VerifyDate]         DATETIME         NULL,
    [JobTitle]           VARCHAR (100)    NULL,
    [CompanyTypeID]      TINYINT          NULL,
    [AboutCompany]       VARCHAR (1000)   NULL,
    [RCIUserID]          INT              NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [ShowEngagements]    BIT              CONSTRAINT [DF__CompanyMa__ShowE__3E38D4FC] DEFAULT ((0)) NULL,
    [RegistrationSource] VARCHAR (50)     NULL,
    [IsVMP]              BIT              NULL,
    [RestrictVisibility] BIT              CONSTRAINT [DF__CompanyMa__Restr__38996686] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_CompanyMaster] PRIMARY KEY CLUSTERED ([CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CompanyMaster_CompanyTypeMaster] FOREIGN KEY ([CompanyTypeID]) REFERENCES [dbo].[CompanyTypeMaster] ([CompanyTypeID]),
    CONSTRAINT [FK_CompanyMaster_ServiceOfferMaster] FOREIGN KEY ([ServiceOfferID]) REFERENCES [dbo].[ServiceOfferMaster] ([ServiceOfferID])
);


GO

  CREATE TRIGGER [dbo].[Trigger_CompanyMaster] ON [dbo].[CompanyMaster]
  INSTEAD OF DELETE
  AS
   SET NOCOUNT ON
   RAISERROR ('DELETE to the CompanyMaster table is not allowed', 16, 1)

GO

