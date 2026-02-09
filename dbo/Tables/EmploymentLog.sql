CREATE TABLE [dbo].[EmploymentLog] (
    [EmploymentLogID]                 INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentID]                    INT              NOT NULL,
    [EmploymentOATXNID]               INT              NULL,
    [EmploymentStartDate]             DATETIME         NULL,
    [EmploymentExpectedEndDate]       DATETIME         NULL,
    [PayRate]                         DECIMAL (18, 2)  NULL,
    [BillRate]                        DECIMAL (18, 2)  NULL,
    [EmploymentProjectStatusMasterID] INT              NULL,
    [ProjectStatusComment]            VARCHAR (1000)   NULL,
    [ProjectStatusDate]               DATETIME         NULL,
    [AnticipatedDate]                 DATETIME         NULL,
    [SelectedForConversionDate]       DATETIME         NULL,
    [EmploymentMasterID]              INT              NULL,
    [CreatedBy]                       INT              NULL,
    [CreatedDate]                     DATETIME         NULL,
    [ModifiedBy]                      INT              NULL,
    [ModifiedDate]                    DATETIME         NULL,
    [SourceComment]                   VARCHAR (100)    NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL
);


GO

