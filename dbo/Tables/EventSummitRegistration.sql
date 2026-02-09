CREATE TABLE [dbo].[EventSummitRegistration] (
    [EventSummitRegistrationID] INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]                 VARCHAR (50)     NULL,
    [LastName]                  VARCHAR (50)     NULL,
    [Email]                     VARCHAR (255)    NULL,
    [Password]                  NVARCHAR (100)   NULL,
    [Mobile]                    VARCHAR (15)     NULL,
    [City]                      VARCHAR (255)    NULL,
    [UserType]                  VARCHAR (50)     NULL,
    [UserTypeID]                INT              NULL,
    [CreatedBy]                 INT              NULL,
    [CreatedDate]               DATETIME         DEFAULT (getdate()) NOT NULL,
    [CompanyID]                 INT              CONSTRAINT [DF_EventSummitRegistration_CompanyID] DEFAULT ((1)) NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    [PasswordHashEncoded]       NVARCHAR (MAX)   NULL,
    [Salt]                      VARBINARY (32)   NULL,
    CONSTRAINT [PK_EventSummitRegistration] PRIMARY KEY CLUSTERED ([EventSummitRegistrationID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

