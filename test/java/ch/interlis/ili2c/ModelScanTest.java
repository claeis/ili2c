package ch.interlis.ili2c;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNotNull;

import org.junit.Ignore;
import org.junit.Test;

import ch.interlis.ili2c.Interlis23.MainRule23Test;
import ch.interlis.ili2c.modelscan.IliFile;
import ch.interlis.ili2c.modelscan.IliModel;

public class ModelScanTest {
    private static final String TEST_IN="test/data/ili24/modelScan/";
    
    @Test
    public void scanFile_eof_comment() {
        IliFile iliFile = ModelScan.scanIliFile(new java.io.File(MainRule23Test.TEST_OUT,"mainRules_eof_commentA.ili"));
        assertNotNull(iliFile);
        assertEquals(2.3,iliFile.getIliVersion(),0.01);
        assertEquals("modelA_eof",((IliModel)iliFile.iteratorModel().next()).getName());
    }
    @Test
    public void completeModel() {
        IliFile iliFile = ModelScan.scanIliFile(new java.io.File(TEST_IN,"CompleteModel.ili"));
        assertNotNull(iliFile);
        assertEquals(2.4,iliFile.getIliVersion(),0.01);
        final IliModel iliModel = (IliModel)iliFile.iteratorModel().next();
        assertEquals("Model",iliModel.getName());
        assertEquals("de",iliModel.getLanguage());
        assertEquals("mailto:user@localhost",iliModel.getIssuer());
        assertEquals("2020-03-23",iliModel.getModelVersion());
        assertEquals(" TEST ",iliModel.getModelVersionExpl());
        assertEquals("mailto:Original24@localhost",iliModel.getMetaValues().getValue("Original"));
    }

}
