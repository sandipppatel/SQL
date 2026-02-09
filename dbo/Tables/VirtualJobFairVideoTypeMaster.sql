CREATE TABLE [dbo].[VirtualJobFairVideoTypeMaster] (
    [VirtualJobFairVideoTypeId]   INT              IDENTITY (1, 1) NOT NULL,
    [VirtualJobFairVideoTypeText] VARCHAR (100)    NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [CreatedDate]                 DATETIME         NOT NULL,
    [IsActive]                    BIT              DEFAULT ((1)) NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([VirtualJobFairVideoTypeId] ASC) WITH (FILLFACTOR = 90)
);


GO

