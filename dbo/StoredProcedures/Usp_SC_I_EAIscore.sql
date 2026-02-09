
CREATE PROCEDURE[Usp_SC_I_EAIscore]
-- =========================================================
-- Author:		 Vishakha Thorave
-- Create date:  11/12/2021
-- Description:	 To Insert EAI Score
-- EXEC command: EXEC [Usp_SC_I_EAIscore] 67 122
-- ==========================================================
@EAIScore INT = 0,
@ReportId INT = 0,
@JobCollectionId INT = 0
AS
BEGIN	
	BEGIN TRY
	SET NOCOUNT ON;
		declare @ScoreId int;		
		IF(@ReportId > 0)
		    BEGIN
				insert into IndicatorScoreOutput (EAIScore)
			    values (@EAIScore)
				SET @ScoreId =IDENT_CURRENT('IndicatorScoreOutput')
		
				insert into IndicatorScoreTxn 
				(
				    IndicatorScoreOutputID,
				    IndicatorSendReportID,
				    SendReportDate)
				values 
				(
				    @ScoreId,
					@ReportId,
				    GETDATE())               
	      END
		IF(@JobCollectionId > 0 AND EXISTS(Select 1 from JobCollection with(nolock) where JobCollectionID = @JobCollectionId))
		    BEGIN
		      IF EXISTS(Select 1 from JobCollectionScore where JobCollectionID = @JobCollectionId)
				 BEGIN
		            update JobCollectionScore 
					set 
					    EAI=@EAIScore,
						ScoreDate=GetDate()
		            where JobCollectionID = @JobCollectionId
			     END
              ELSE
		 	     BEGIN
			  	     Insert into JobCollectionScore
					 (
					    EAI,
				        ScoreDate,
				        JobCollectionID)
				     values(
					    @EAIScore,
				        GetDate(),
				        @JobCollectionId)
			     END
		 END
		SELECT  @ScoreId;
	END TRY
	BEGIN CATCH 
        EXEC dbo.Usperrorhandling;
	END CATCH;
    SET NOCOUNT OFF;
END

GO

