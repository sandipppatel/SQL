

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [usp_Selection_SetPriority] 
/*
	Author		:	Haresh 
	Created date:	09/27/2016
	Description	:	Requirement Sub Client...
 	Parameters	:	EXEC	 [dbo].[usp_Selection_SetPriority]
							@priorityID  = 1 ,
							@candidateIDs =  NULL 
*/
(@priorityID INT = 0,
@SelectionIDs VARCHAR(MAX) = NULL)
AS

BEGIN
  BEGIN TRY
		SET NOCOUNT ON

		DECLARE @tblSelection TABLE
			(
			  rowId INT,
			  SelectionID INT
			)

		INSERT INTO @tblSelection 
			SELECT *
			FROM DelimitedSplit8K(@SelectionIDs, ',')

   
	   UPDATE Selection
			SET PriorityID = @priorityID
	   WHERE SelectionID in (SELECT SelectionID FROM @tblSelection )

    SELECT 1 AS SUCCESS
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

