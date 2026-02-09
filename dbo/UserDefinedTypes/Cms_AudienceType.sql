CREATE TYPE [dbo].[Cms_AudienceType] AS TABLE (
    [FirstName]         NVARCHAR (100) NULL,
    [LastName]          NVARCHAR (100) NULL,
    [Email]             NVARCHAR (255) NULL,
    [Phone]             NVARCHAR (20)  NULL,
    [Location]          NVARCHAR (100) NULL,
    [Skills]            NVARCHAR (500) NULL,
    [Source]            NVARCHAR (50)  NULL,
    [IsSubscribedEmail] BIT            NULL,
    [IsSubscribedSMS]   BIT            NULL,
    [CreatedAt]         DATETIME       NOT NULL);


GO

