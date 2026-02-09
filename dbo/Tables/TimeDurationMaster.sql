CREATE TABLE [dbo].[TimeDurationMaster] (
    [TimeDurationID]   INT              IDENTITY (1, 1) NOT NULL,
    [TimeDurationName] VARCHAR (50)     NOT NULL,
    [IsActive]         BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]        INT              NOT NULL,
    [CreatedDate]      DATETIME         NOT NULL,
    [ModifiedBy]       INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TimeDurationMaster] PRIMARY KEY CLUSTERED ([TimeDurationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

