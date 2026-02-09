CREATE TABLE [dbo].[Erm_MedicaidActivityTypes] (
    [ActivityTypeId]   INT            IDENTITY (1, 1) NOT NULL,
    [ActivityTypeText] NVARCHAR (500) NULL,
    [Description]      NVARCHAR (MAX) NULL,
    [CreatedBy]        INT            NOT NULL,
    [CreatedDate]      DATETIME       NOT NULL,
    [ModifiedBy]       INT            NOT NULL,
    [ModifiedDate]     DATETIME       NULL,
    PRIMARY KEY CLUSTERED ([ActivityTypeId] ASC)
);


GO

