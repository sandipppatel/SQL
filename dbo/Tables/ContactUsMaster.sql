CREATE TABLE [dbo].[ContactUsMaster] (
    [ContactUsId]         INT              IDENTITY (1, 1) NOT NULL,
    [FullName]            VARCHAR (100)    NOT NULL,
    [EmailAddress]        VARCHAR (255)    NOT NULL,
    [Message]             VARCHAR (1000)   NOT NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_ContactUsMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [PhoneNo]             VARCHAR (15)     NULL,
    [IsEmployer]          BIT              CONSTRAINT [DF_ContactUsMaster_IsEmployer] DEFAULT ((0)) NOT NULL,
    [OrganizationName]    VARCHAR (100)    NULL,
    [TenantId]            INT              NULL,
    [ContactUsCategoryID] INT              NULL,
    [City]                NVARCHAR (100)   NULL,
    [State]               NVARCHAR (100)   NULL,
    [Country]             NVARCHAR (100)   NULL,
    [ZipCode]             NVARCHAR (100)   NULL,
    [ContactUserTypeID]   INT              DEFAULT ((1)) NULL,
    [IsSubscribed]        BIT              CONSTRAINT [DF__ContactUs__IsSub__3DA63A24] DEFAULT ((0)) NULL,
    [HasDiversityProgram] BIT              DEFAULT ((0)) NULL,
    [Address]             NVARCHAR (200)   NULL,
    [CategoryId]          INT              NULL,
    [QuestionId]          INT              NULL,
    [ContactUsReasonID]   INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [InterestedInId]      INT              CONSTRAINT [DF__ContactUs__INTER__56ED43F2] DEFAULT ((0)) NULL,
    [JobTitle]            VARCHAR (200)    NULL,
    CONSTRAINT [PK_ContactUsMaster] PRIMARY KEY CLUSTERED ([ContactUsId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([ContactUserTypeID]) REFERENCES [dbo].[ContactUserTypeMaster] ([ContactUserTypeID]),
    FOREIGN KEY ([ContactUserTypeID]) REFERENCES [dbo].[ContactUserTypeMaster] ([ContactUserTypeID]),
    FOREIGN KEY ([ContactUserTypeID]) REFERENCES [dbo].[ContactUserTypeMaster] ([ContactUserTypeID]),
    FOREIGN KEY ([ContactUserTypeID]) REFERENCES [dbo].[ContactUserTypeMaster] ([ContactUserTypeID]),
    FOREIGN KEY ([ContactUserTypeID]) REFERENCES [dbo].[ContactUserTypeMaster] ([ContactUserTypeID]),
    FOREIGN KEY ([ContactUserTypeID]) REFERENCES [dbo].[ContactUserTypeMaster] ([ContactUserTypeID]),
    CONSTRAINT [FK__ContactUs__Conta__4E5FBD8D] FOREIGN KEY ([ContactUsReasonID]) REFERENCES [dbo].[ContactUsReason] ([ContactUsReasonID]),
    CONSTRAINT [FK_ContactUsMaster_ContactUsCategory] FOREIGN KEY ([ContactUsCategoryID]) REFERENCES [dbo].[ContactUsCategory] ([ContactUsCategoryID])
);


GO

