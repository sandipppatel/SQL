CREATE TABLE [dbo].[RequirementDailyStatusUpdate] (
    [RequirementDailyStatusUpdateID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]                  INT              NOT NULL,
    [TLRemarks]                      VARCHAR (500)    NULL,
    [QueFirst]                       VARCHAR (500)    NULL,
    [QueSec]                         VARCHAR (500)    NULL,
    [QueThird]                       VARCHAR (500)    NULL,
    [CreatedBy]                      INT              NULL,
    [CreateDate]                     DATETIME         NULL,
    [CompanyID]                      TINYINT          NULL,
    [AMRemarks]                      VARCHAR (500)    NULL,
    [SDMRemarks]                     VARCHAR (500)    NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementDailyStatusUpdate] PRIMARY KEY CLUSTERED ([RequirementDailyStatusUpdateID] ASC) WITH (FILLFACTOR = 90)
);


GO

