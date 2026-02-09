CREATE TABLE [dbo].[ContactUsReason] (
    [ContactUsReasonID] INT              IDENTITY (1, 1) NOT NULL,
    [ReasonText]        VARCHAR (500)    NOT NULL,
    [IsActive]          BIT              CONSTRAINT [DF_ContactUsReason_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedBy]         INT              NOT NULL,
    [CreatedDate]       DATETIME         CONSTRAINT [DF_ContactUsReason_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [CompanyUserTypeID] INT              NULL,
    CONSTRAINT [PK_ContactUsReason] PRIMARY KEY CLUSTERED ([ContactUsReasonID] ASC) WITH (FILLFACTOR = 90)
);


GO

