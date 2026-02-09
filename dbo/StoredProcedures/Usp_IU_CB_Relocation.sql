CREATE PROCEDURE [Usp_IU_CB_Relocation] 
/*
Author		:	Haresh
Created ON.	:	09-DEC-2015
Description :	insert update for CB relocation of candidate
Parameter	:	exec [Usp_IU_CB_Relocation]
				@@CandidateID = NULL, 
				
*/
@CandidateID INT = NULL,
@XMLdata XML=NULL

AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
			
			
			DECLARE @tblLocation TABLE
			(
			  rowId INT IDENTITY,
			  CityName VARCHAR(200),
			  StateShortName VARCHAR(200)
			)

			INSERT INTO @tblLocation(CityName,StateShortName)
    			SELECT
					t.value('(CityName/text())[1]','varchar(200)')AS CityName ,
					t.value('(StateShortName/text())[1]','varchar(200)')AS StateShortName
				FROM
					@XMLdata.nodes('/Relocations/ExtLocation')AS TempTable(t)

			--loop through each req
			DECLARE @StateIDs VARCHAR(500),@CityIDs VARCHAR(500)


			SELECT @CityIDs= STUFF((SELECT ','+ str(cm.CityID) 
				FROM @tblLocation tl
				INNER JOIN CityMaster cm ON cm.CityName=tl.CityName
					INNER JOIN StateMaster sm ON sm.StateShortName=tl.StateShortName
					AND sm.StateID=cm.StateID					
				FOR XML PATH('')),1,2,'')


			SELECT @StateIDs= STUFF((SELECT ','+ STR(sm.StateID) 
				FROM @tblLocation tl
					INNER JOIN StateMaster sm ON sm.StateShortName=tl.StateShortName
					WHERE  tl.CityName IS NULL
				FOR XML PATH('')),1,2,'')

			EXEC usp_Candidate_Relocation @CandidateID,@CityIDs,@StateIDs
		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

