
CREATE PROCEDURE [Beta_usp_IU_Candidate_Relocation] 
--=================================================
	--Author		:	HARESH KYADA
	--Updated ON.	:	09/12/2017
	--Description :	Insert/update Candidate Relocation Details
	--Parameter	:	Exec [dbo].[usp_IU_Candidate_Relocation] 
			--	@CandidateID = 865789,
			--	@Cities = N'1791,2383,14342,14342,1971' 
			--,@States = N'34,5'
--==================================================
(
@CandidateID INT = 0
,@Cities VARCHAR(MAX) = NULL
,@States VARCHAR(MAX) = NULL
,@FromCareerBuilder BIT=0
,@Relocation BIT=0
,@CompanyID TINYINT=NULL
)
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	DECLARE @CBCity varchar(max)=null
	DECLARE @CBStates varchar(max)=null
	DECLARE @tblCitys TABLE(rowId INT identity,CityName varchar(200))
	DECLARE @tblStates TABLE(rowId INT identity,StateName varchar(200))
	IF(@CandidateID<>0)
		BEGIN
			UPDATE [dbo].[CandidateMaster]
				SET Relocation=@Relocation
				WHERE  CandidateID =@CandidateID 
		
		IF(@FromCareerBuilder=1)
			BEGIN
			
				INSERT INTO @tblCitys(CityName)
    				SELECT Data FROM Split(@Cities, ',')
				INSERT INTO @tblStates(StateName)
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
				SELECT  cm.CityID,sm.StateID,cm.CityName,sm.StateShortName 
				FROM CityMaster cm WITH(NOLOCK)  
					inner join StateMaster sm WITH(NOLOCK) ON sm.StateID=cm.StateID					
					inner join @tblCitys tc 
					ON ltrim(rtrim(cm.CityName+'-'+sm.StateShortName))=tc.CityName					
				
				SELECT @CBCity= STUFF((SELECT DISTINCT ','+ LTRIM(STR(cm.CityID))
					FROM @tblLocation tl
					inner join CityMaster cm WITH(NOLOCK)  ON cm.CityName=tl.CityName
						inner join StateMaster sm WITH(NOLOCK)  ON sm.StateShortName=tl.StateShortName
						and sm.StateID=cm.StateID					
					for xml path('')),1,1,'')


				SELECT @CBStates= STUFF((select distinct ','+ ltrim(str(sm.StateID)) 
					FROM @tblStates tl
						inner join StateMaster sm on sm.StateShortName=tl.StateName						
					for xml path('')),1,1,'')

				SET @Cities=@CBCity
				SET @States=@CBStates
			END
		ELSE
			BEGIN
				INSERT INTO @tblCitys(CityName)
    				SELECT Data FROM Split(@Cities, ',')
	
				SELECT @Cities= STUFF((SELECT ','+ LTRIM(STR(cm.CityID)) 
					FROM CityMaster cm WITH(NOLOCK)
					INNER JOIN StateMaster sm WITH(NOLOCK)
						ON cm.StateID=sm.StateID
				WHERE CityName +'('+sm.StateShortName+')' 
					in (SELECT ltrim(rtrim(CityName)) FROM  @tblCitys)
					FOR XML PATH('')),1,1,'')


				INSERT INTO @tblStates(StateName)
    				SELECT Data FROM Split(@States, ',')

				SELECT @States=	STUFF((SELECT ','+ LTRIM(STR(sm.StateID)) 
					FROM StateMaster sm WITH(NOLOCK)				
					WHERE StateName
						in (SELECT ltrim(rtrim(StateName)) FROM  @tblStates)
						FOR XML PATH('')),1,1,'')
			END


		-----Insert City Relocation 
		DECLARE @TblCity TABLE(rowId INT,CityID INT)

		INSERT INTO @TblCity 
			SELECT * FROM DelimitedSplit8K(@Cities, ',') 
    
		DELETE FROM CandidateRelocation WHERE CandidateID = @CandidateID 
			AND CityID IS NOT NULL 
			AND CityID NOT IN (SELECT CityID FROM @TblCity )
	
		INSERT INTO CandidateRelocation(StateID,CityID,CandidateID,CompanyID)
		SELECT null,CityID,@CandidateID,@CompanyID
			FROM @TblCity WHERE CityID 
				NOT IN(SELECT CityID FROM CandidateRelocation WITH(NOLOCK)
					 WHERE CandidateID = @CandidateID AND CityID IS NOT NULL )
			
	-----END City Relocation 

	---Insert State Relocation
		DECLARE @TblState TABLE(rowId INT,StateID INT)

		INSERT INTO @TblState SELECT * FROM DelimitedSplit8K(@States, ',')

		DELETE FROM CandidateRelocation WHERE CandidateID = @CandidateID 
			AND CityID IS NULL AND StateID IS NOT NULL AND StateID NOT IN (
			SELECT StateID FROM @TblState)

		INSERT INTO CandidateRelocation(StateID,CityID,CandidateID,CompanyID)
		SELECT StateID,NULL,@CandidateID,@CompanyID
			FROM @TblState WHERE  StateID
				NOT IN(SELECT StateID FROM CandidateRelocation WITH(NOLOCK) WHERE CandidateID = @CandidateID AND CityID IS NULL)

		--End State Relocation
	END		
    
    SET NOCOUNT OFF
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH

END

GO

