CREATE TABLE [dbo].[CallStatusMaster] (
    [CallStatusID]   TINYINT       IDENTITY (1, 1) NOT NULL,
    [CallStatusText] VARCHAR (200) NOT NULL,
    [IsActive]       BIT           NOT NULL,
    CONSTRAINT [PK_CallStatusMaster] PRIMARY KEY CLUSTERED ([CallStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

