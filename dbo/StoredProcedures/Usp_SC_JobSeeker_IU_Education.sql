
CREATE PROCEDURE  [Usp_SC_JobSeeker_IU_Education]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09 SEPT 2022
-- Description	: Insert or Update job seeker Education
-- =============================================

@CandidateEducationTxnID INT=0
,@CandidateID INT=0
,@SchoolName VARCHAR(250)
,@DegreeName VARCHAR(250)=NULL
,@AreaOfStudy VARCHAR(250)=NULL
,@Description VARCHAR(500)=NULL
,@StartDate DATETIME=NULL
,@EndDate DATETIME=NULL
,@Address VARCHAR(250)=NULL
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		 
		
		IF(@CandidateID>0)
			BEGIN
				IF (@CandidateEducationTxnID=0)
					BEGIN
						INSERT INTO CandidateEducationtxn(CandidateID,SchoolName,DegreeName,AreaOfStudy,Description,StartDate,EndDate,Address)
						VALUES(@CandidateID,@SchoolName,@DegreeName,@AreaOfStudy,@Description,@StartDate,@EndDate,@Address)
						SET  @CandidateEducationTxnID=IDENT_CURRENT('CandidateEducationtxn')
					END
				ELSE
					BEGIN
						UPDATE CandidateEducationtxn
							SET SchoolName=@SchoolName
							,DegreeName=@DegreeName
							,AreaOfStudy=@AreaOfStudy
							,Description=@Description
							,StartDate=@StartDate
							,EndDate=@EndDate
							,Address =@Address
						WHERE CandidateEducationTxnID=@CandidateEducationTxnID AND CandidateID=@CandidateID
					END								
			END

SELECT @CandidateEducationTxnID;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

