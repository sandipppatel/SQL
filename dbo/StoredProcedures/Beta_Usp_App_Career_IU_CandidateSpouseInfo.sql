

CREATE PROCEDURE [Beta_Usp_App_Career_IU_CandidateSpouseInfo]
--==============================================================
--Author		:	Surbhi Yadav
--Created ON.	:	08-06-2021
--Description	:   Insert Candidate Spouse Info
--Parameters	:   exec Beta_Usp_App_Career_IU_CandidateSpouseInfo 				
--=============================================================

	@Names varchar(Max)=null
	,@DOBs varchar(Max)=null
	,@SSNs varchar(Max)=null
	,@CandidatePlanTxnIDs varchar(Max)=null
	,@Gender varchar(Max)=NULL
	AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT	
		
		
		DECLARE @tblName AS TABLE (ID  INT IDENTITY(1,1), tempName varchar(255) )
		DECLARE @tblDOB AS TABLE (ID  INT IDENTiTY(1,1) ,tempDOB varchar(255))
		DECLARE @tblSSN AS TABLE (ID  INT IDENTITY(1,1), tempSSN varchar(255) )
		DECLARE @tblCandidatePlanTxnID AS TABLE (ID  INT IDENTiTY(1,1) ,tempCandidatePlanTxnID INT)
		DECLARE @GenderID AS TABLE (ID  INT IDENTiTY(1,1) ,Gender varchar(255))
		
		
		INSERT INTO @tblName(tempName)
		SELECT [Value] FROM String_Split(@Names,',')
		
		INSERT INTO @tblDOB(tempDOB)
		SELECT [Value] FROM String_Split(@DOBs,',')

		INSERT INTO @tblSSN(tempSSN)
		SELECT [Value] FROM String_Split(@SSNs,',')
		
		INSERT INTO @tblCandidatePlanTxnID(tempCandidatePlanTxnID)
		SELECT [Value] FROM String_Split(@CandidatePlanTxnIDs,',')
					
		INSERT INTO @GenderID(Gender)
		SELECT [Value] FROM String_Split(@Gender,',')

		DECLARE @Max INT = 0, @Min INT = 1
		SELECT  @Max = COUNT(1) FROM @tblName

		While @Min <= @Max
			BEGIN
				DECLARE @tempName VARCHAR(255) = NULL
				DECLARE @tempDOB VARCHAR(255) = NULL            
				DECLARE @tempSSN VARCHAR(255) = NULL
				DECLARE @G VARCHAR(255) = NULL
				DECLARE @tempCandidatePlanTxnID INT = NULL

				SELECT @tempName = tempName From @tblName where ID=@Min
				SELECT @tempDOB = tempDOB From @tblDOB where ID=@Min
				SELECT @tempSSN = tempSSN From @tblSSN where ID=@Min
				SELECT @tempCandidatePlanTxnID = tempCandidatePlanTxnID From @tblCandidatePlanTxnID where ID=@Min
				SELECT @G = Gender From @GenderID where ID=@Min

				INSERT INTO [dbo].CandidateSpouseInfo
				(
					 DependentName
					,DOB
					,SSN
					,CandidatePlanTxnID
					,CreatedDate
					,Gender
				)
				VALUES
				(	@tempName
					,@tempDOB
					,@tempSSN
					,@tempCandidatePlanTxnID								
					,GETDATE()
					,@G
				)	
										
				SET @ID = IDENT_CURRENT('CandidateSpouseInfo')	
                SET @Min = @Min + 1
			  END 
				 SELECT 'Successfully added' AS Message,1 AS Status,@ID AS CandidateSpouseInfoID								
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT 'something went wrong' AS Message,0 AS Status	
	END CATCH;
END

GO

