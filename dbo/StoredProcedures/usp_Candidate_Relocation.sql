CREATE PROCEDURE [usp_Candidate_Relocation] 
/*
Author		:	Nehal & Haresh & Nikita.
Updated ON.	:	20/08/2015
Description :	Insert/update Candidate Relocation Details
Parameter	:	Exec [dbo].[usp_Candidate_Relocation] 
				@CandidateID = 865789,
				@Cities = N'1791,2383,14342,14342,1971' 
				,@States = N'34,5'
*/
(
@CandidateID INT = 0,
@Cities VARCHAR(MAX) = NULL,
@States VARCHAR(MAX) = NULL,
@FromCareerBuilder bit=0

)
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	DECLARE @CBCity varchar(max)=null
	DECLARE @CBStates varchar(max)=null

	IF(@FromCareerBuilder=1)
		BEGIN
			DECLARE @tblCitys TABLE(rowId INT identity,CityName varchar(200))
			DECLARE @tblStates TABLE(rowId INT identity,StateShortName varchar(200))
			
			INSERT INTO @tblCitys(CityName)
    			SELECT Data FROM Split(@Cities, ',')
			INSERT INTO @tblStates(StateShortName)
    			SELECT Data FROM Split(@States, ',')					
			
			DECLARE @tblLocation TABLE
			(
			  rowId INT identity,
			  CityID int ,
			  StateID int ,
			  CityName varchar(200),
			  StateShortName varchar(200)
			)

			INSERT INTO @tblLocation(CityID,StateID,CityName,StateShortName)
			SELECT  cm.CityID,osm.StateID,cm.CityName,ts.StateShortName 
			FROM @tblCitys tc 
				left join CityMaster cm WITH(NOLOCK)  ON cm.CityName=tc.CityName
				inner join StateMaster sm WITH(NOLOCK) ON sm.StateID=cm.StateID
				right join @tblStates ts ON ts.StateShortName=sm.StateShortName
				inner  join StateMaster osm ON osm.StateShortName=ts.StateShortName					
				
			SELECT @CBCity= STUFF((SELECT ','+ LTRIM(STR(cm.CityID))
				FROM @tblLocation tl
				inner join CityMaster cm WITH(NOLOCK)  ON cm.CityName=tl.CityName
					inner join StateMaster sm WITH(NOLOCK)  ON sm.StateShortName=tl.StateShortName
					and sm.StateID=cm.StateID					
				for xml path('')),1,1,'')


			SELECT @CBStates= STUFF((select ','+ ltrim(str(sm.StateID)) 
				FROM @tblLocation tl
					inner join StateMaster sm on sm.StateShortName=tl.StateShortName
					WHERE  tl.CityID is null
				for xml path('')),1,1,'')

			set @Cities=@CBCity
			set @States=@CBStates
		END





    -----Insert City Relocation 
    DECLARE @min INT
    DECLARE @max INT
    DECLARE @CityID INT
    DECLARE @TblCity TABLE(rowId INT,CityID INT)

    INSERT INTO @TblCity 
		SELECT * FROM DelimitedSplit8K(@Cities, ',') 


    SELECT @min = MIN(rowid), @max = MAX(rowid)  FROM @TblCity
    
    DELETE FROM CandidateRelocation WHERE CandidateID = @CandidateID 
	and CityID is not null AND CityID NOT IN (SELECT CityID FROM @TblCity )

    WHILE (@min <= @max)
      BEGIN
        SELECT @CityID = CityID FROM @TblCity WHERE rowId = @min
	        IF @CityID<>0
				BEGIN
					IF NOT EXISTS(SELECT * FROM CandidateRelocation With(Nolock) WHERE CandidateID = @CandidateID AND CityID = @CityID )
						BEGIN
							INSERT INTO CandidateRelocation(StateID,CityID,CandidateID)
								SELECT null,@CityID,@CandidateID
						END
				END
        SET @min = @min + 1
      END
-----END City Relocation 

---Insert State Relocation
	DECLARE @StateID INT 
	DECLARE @mins INT 
	DECLARE @maxs INT
	DECLARE @TblState TABLE(rowId INT,StateID INT)

    INSERT INTO @TblState SELECT * FROM DelimitedSplit8K(@States, ',')

    SELECT @mins = MIN(rowid), @maxs = MAX(rowid) FROM @TblState
    
    DELETE FROM CandidateRelocation WHERE CandidateID = @CandidateID and CityID is null and StateID is not null AND StateID NOT IN (
        SELECT StateID FROM @TblState)

    WHILE (@mins <= @maxs)
      BEGIN
        SELECT @StateID = StateID FROM @TblState WHERE rowId = @mins
		if @StateID<>0
			begin
				IF NOT EXISTS(SELECT * FROM CandidateRelocation With(Nolock) WHERE CandidateID = @CandidateID AND StateID = @StateID)
					BEGIN
						
						INSERT INTO CandidateRelocation(StateID,CityID,CandidateID)
						SELECT @StateID,null,@CandidateID
					END
				END
			SET @mins = @mins + 1
		end
	
	--End State Relocation
	
    SELECT 0 AS Success
    SET NOCOUNT OFF

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH

END

GO

