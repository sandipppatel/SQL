CREATE PROCEDURE [Usp_Get_Candidate_ReferralSheet_MilitaryInfo]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 21-02-2017
-- Description	: Get All Record of MILITARY INFO
--- exec Usp_Get_Candidate_ReferralSheet_MilitaryInfo 952672
-- =============================================
@CandidateID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @UniqueID VARCHAR(50)= NULL;
             DECLARE @UserID INT= NULL;
             -- --- --- --- Set Veterans import UserID from CandidateID -- --- - -- --  -
             SELECT @UniqueID = PortalResumeID
             FROM CandidatePortal
             WHERE CandidateID = @CandidateID
                   AND PortalNameID = 12;
             SELECT @UserID = UserID
             FROM VeteranUserMaster
             WHERE VeteranUniqueID = @UniqueID;
             -- -- - - --- - -- End of set value - - -- - -- - - -
             -- -- - -- - - Set Military serviceID - - - -- --  -
             DECLARE @VeteranUserMilitaryServiceID INT;
             SELECT @VeteranUserMilitaryServiceID = VeteranUserMilitaryServiceID
             FROM VeteranUserMilitaryService WITH (nolock)
             WHERE UserID = @UserID;
             -- - -- - - - End of Set value-- - --- -- - - -- -- 
             -- -- - -- Header Info--- - -- - - 
             EXEC Usp_Get_Candidate_HeaderInfo
                  @CandidateID = @CandidateID;
             --- - ---End of header- -- - -- 
             --*--*- Military Section --*--*--*--
             SELECT ms.VeteranUserMilitaryServiceID,
                    MilitaryInstallation,
                    VeteranUserMilitaryServiceTypeID,
                    ServiceToDisabilitiesID,
                    BarriersToEmployment,
                    CreatedBy,
                    CreatedDate,
                    EASAndETS,
                    UserID,
                    doc.VeteranUserMilitaryDD214FormID,
                    doc.DocumentExtension,
                    doc.DocumentName,
                    doc.DocumentType
             FROM VeteranUserMilitaryService ms WITH (NOLOCK)
                  LEFT JOIN VeteranUserMilitaryDD214Form doc WITH (NOLOCK) ON doc.VeteranUserMilitaryServiceID = ms.VeteranUserMilitaryServiceID
             WHERE UserID = @UserID;
             SELECT VeteranUserMilitaryServiceBilletID,
                    VeteranUserMilitaryServiceID,
                    BilletName,
                    StartLiving,
                    EndLiving,
                    OccupationSpecification,
                    Unit,
                    BilletRank,
                    BilletGrade,
                    MOSorCurrentWorkDescribe,
                    BilletAccomplishment,
                    AwardReceivedWhileBillet
             FROM VeteranUserMilitaryServiceBillet WITH (nolock)
             WHERE VeteranUserMilitaryServiceID = @VeteranUserMilitaryServiceID;
             SELECT VeteranUserFormalMilitarySchoolID,
                    VeteranUserMilitaryServiceID,
                    SchoolName,
                    HonorID
             FROM VeteranUserFormalMilitarySchool WITH (nolock)
             WHERE VeteranUserMilitaryServiceID = @VeteranUserMilitaryServiceID;
             SELECT VeteranUserMilitaryCertificatesID,
                    VeteranUserMilitaryServiceID,
                    CertificateName
             FROM VeteranUserMilitaryCertificates WITH (nolock)
             WHERE VeteranUserMilitaryServiceID = @VeteranUserMilitaryServiceID;
             SELECT VeteranUserProfessionalMilitarySchoolID,
                    VeteranUserMilitaryServiceID,
                    CourseName
             FROM VeteranUserProfessionalMilitarySchool WITH (nolock)
             WHERE VeteranUserMilitaryServiceID = @VeteranUserMilitaryServiceID;

             --*--*- End Military Section --*--*--*

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

