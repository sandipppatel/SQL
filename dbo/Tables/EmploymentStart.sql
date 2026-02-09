CREATE TABLE [dbo].[EmploymentStart] (
    [EmploymentStartID]           INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID]           INT              NOT NULL,
    [EmploymentExpectedStartDate] DATETIME         NULL,
    [ModifiedDate]                DATETIME         NULL,
    [UserID]                      INT              NOT NULL,
    [CompanyID]                   TINYINT          NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentStart] PRIMARY KEY CLUSTERED ([EmploymentStartID] ASC) WITH (FILLFACTOR = 90)
);


GO

