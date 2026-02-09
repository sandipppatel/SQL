

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Beta_usp_U_Selection_SetPriority] 
/*
	Author		:	Haresh Kyada
	Created date:	24/10/2018	
*/
(
@PriorityID INT = 0,
@SelectionIDs VARCHAR(MAX) = NULL
)
AS
BEGIN
  BEGIN TRY
		SET NOCOUNT ON

		DECLARE @tblSelection TABLE(rowId INT,SelectionID INT)

		INSERT INTO @tblSelection 
			SELECT * FROM DelimitedSplit8K(@SelectionIDs, ',')
   
	   UPDATE Selection
			SET PriorityID =CASE WHEN PriorityID in(1,2,3,4) THEN  @PriorityID ELSE PriorityID END
	   WHERE SelectionID in (SELECT SelectionID FROM @tblSelection)
	   
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

