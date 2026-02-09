
CREATE PROCEDURE[Usp_SC_updateEAIscore]

-- =========================================================
-- Author:		Vishakha Thorave
-- Create date: 11/12/2021
-- Description:	
-- Parameters:  EXEC [Usp_SC_updateEAIscore] 
-- ==========================================================
	-- Add the parameters for the stored procedure here
@EAIScore INT = 0,
@ReportId INT = 0	
AS
BEGIN	
	BEGIN TRY
	SET NOCOUNT ON;

	   declare @ScoreId int;
		
		    insert into IndicatorScoreOutput (EAIScore) values (@EAIScore)
		    select @ScoreId = Scope_Identity()
			insert into IndicatorScoreTxn (IndicatorScoreOutputID,IndicatorSendReportID	,SendReportDate)
			values (@ScoreId ,@ReportId,GETDATE())

	  select  1;
	 END TRY
	 BEGIN CATCH 
        select 2;    
        EXEC dbo.Usperrorhandling;
        END CATCH;
    SET NOCOUNT OFF;
END

GO

